<template>
  <div class="student">
    <div class="lesson-card">
      <div>
        <div class="tag">Студент</div>
        <h2 class="title">{{ auth.name }}</h2>
        <p class="info">
          {{ deviceId ? 'Устройство привязано' : 'Привяжите устройство один раз' }}
        </p>
      </div>
    </div>

    <div v-if="!deviceId" class="bind-box">
      <h3 class="scan-title">Привязка устройства</h3>
      <p class="scan-sub">
        Для защиты от отметок с чужих телефонов привяжите это устройство один раз.
      </p>
      <button type="button" class="btn-blue" :disabled="binding" @click="bindDevice">
        {{ binding ? 'Привязка...' : 'Привязать это устройство' }}
      </button>
      <p v-if="error" class="err-text">{{ error }}</p>
    </div>

    <div v-else-if="done" class="done-box">
      <div class="done-title">{{ doneTitle }}</div>
      <p class="done-text">Время отметки: <strong>{{ doneTime }}</strong></p>
      <button type="button" class="btn-outline" @click="done = false">
        Сканировать снова
      </button>
    </div>

    <div v-else class="scan-card">
      <h3 class="scan-title">Отметка по QR-коду</h3>
      <p class="scan-sub">Наведите камеру телефона на QR-код преподавателя</p>

      <div class="camera-box">
        <div v-show="camOn" class="video-wrap">
          <video ref="videoEl" class="video" playsinline muted />
          <div class="overlay-frame">
            <span class="c tl" />
            <span class="c tr" />
            <span class="c bl" />
            <span class="c br" />
            <div class="beam" />
          </div>
        </div>

        <div v-if="!camOn" class="frame">
          <span class="c tl" />
          <span class="c tr" />
          <span class="c bl" />
          <span class="c br" />
          <div class="beam" />
        </div>

        <canvas ref="canvasEl" class="hidden-canvas" />

        <p v-if="camError" class="cam-err">{{ camError }}</p>

        <div class="cam-btns">
          <button v-if="!camOn" type="button" class="btn-blue" @click="startCamera">
            Включить камеру и сканировать
          </button>
          <button v-else type="button" class="btn-stop" @click="stopCamera">
            Остановить камеру
          </button>
        </div>
      </div>

      <div class="manual-row">
        <input
          v-model="manualToken"
          type="text"
          class="input"
          placeholder="Или вставьте QR-токен вручную"
        />
        <button type="button" class="btn-outline" @click="submitMark(manualToken)">
          Отправить
        </button>
      </div>

      <p v-if="error" class="err-text">{{ error }}</p>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import jsQR from 'jsqr'
import { createDeviceKeyPair, signMarkMessage } from '@/api/crypto'
import { apiBindDevice, apiCreateMark, reasonLabels } from '@/api/backend'

const props = defineProps({
  auth: Object,
  demoInNetwork: {
    type: Boolean,
    default: null
  }
})

const emit = defineEmits(['scanned', 'log'])

const binding = ref(false)
const error = ref('')
const deviceId = ref(Number(localStorage.getItem('tsu_device_id') || 0) || null)

const videoEl = ref(null)
const canvasEl = ref(null)
const camOn = ref(false)
const camError = ref('')
const manualToken = ref('')
const done = ref(false)
const doneTitle = ref('Вы отмечены на занятии')
const doneTime = ref('')

let stream = null
let rafId = null

function getStoredPrivateKey() {
  const raw = localStorage.getItem('tsu_device_priv_jwk')
  return raw ? JSON.parse(raw) : null
}

async function bindDevice() {
  error.value = ''
  binding.value = true
  try {
    const pair = await createDeviceKeyPair()
    const res = await apiBindDevice(props.auth.token, pair.publicKeyB64)
    emit('log', { action: 'POST /api/device', status: res.status, data: res.data })
    if (res.ok && res.data.device_id) {
      deviceId.value = res.data.device_id
      localStorage.setItem('tsu_device_id', String(res.data.device_id))
      localStorage.setItem('tsu_device_priv_jwk', JSON.stringify(pair.privateJwk))
    } else if (res.status === 409) {
      error.value = 'У этого студента уже привязано устройство в базе.'
    } else {
      error.value = 'Ошибка привязки устройства'
    }
  } catch (e) {
    error.value = 'Не удалось создать ключ (требуется HTTPS или localhost)'
  } finally {
    binding.value = false
  }
}

function stopCamera() {
  if (rafId) {
    cancelAnimationFrame(rafId)
    rafId = null
  }
  if (stream) {
    stream.getTracks().forEach((t) => t.stop())
    stream = null
  }
  camOn.value = false
}

async function startCamera() {
  camError.value = ''
  error.value = ''
  if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
    camError.value = 'Камера недоступна (нужен HTTPS).'
    return
  }
  try {
    stream = await navigator.mediaDevices.getUserMedia({
      video: { facingMode: { ideal: 'environment' } },
      audio: false
    })
    camOn.value = true
    videoEl.value.srcObject = stream
    await videoEl.value.play()
    tick()
  } catch (e) {
    camError.value = 'Нет доступа к камере. Разрешите камеру в браузере.'
    stopCamera()
  }
}

function tick() {
  if (!camOn.value || !videoEl.value || !canvasEl.value) return
  const video = videoEl.value
  const canvas = canvasEl.value
  if (video.readyState === video.HAVE_ENOUGH_DATA) {
    canvas.width = video.videoWidth
    canvas.height = video.videoHeight
    const ctx = canvas.getContext('2d')
    ctx.drawImage(video, 0, 0, canvas.width, canvas.height)
    const img = ctx.getImageData(0, 0, canvas.width, canvas.height)
    const found = jsQR(img.data, img.width, img.height)
    if (found && found.data) {
      stopCamera()
      submitMark(found.data)
      return
    }
  }
  rafId = requestAnimationFrame(tick)
}

async function submitMark(rawToken) {
  error.value = ''
  const token = (rawToken || '').trim()
  if (!token) return

  const priv = getStoredPrivateKey()
  if (!deviceId.value || !priv) {
    error.value = 'Сначала привяжите устройство'
    return
  }

  const clientTime = new Date().toISOString()
  const message = [token, deviceId.value, clientTime].join('|')
  const signature = await signMarkMessage(priv, message)

  const payload = {
    device_id: deviceId.value,
    token,
    client_time: clientTime,
    signature
  }
  if (props.demoInNetwork !== null) {
    payload.demo_in_network = props.demoInNetwork
  }

  const res = await apiCreateMark(props.auth.token, payload)
  emit('log', { action: 'POST /api/marks', status: res.status, data: res.data })

  if (res.ok && (res.data.status === 'accepted' || res.data.status === 'already_accepted')) {
    const now = new Date().toTimeString().slice(0, 5)
    doneTime.value = now
    doneTitle.value = res.data.status === 'already_accepted'
      ? 'Вы уже отмечены в этом окне'
      : 'Вы отмечены на занятии'
    done.value = true
    manualToken.value = ''
    emit('scanned', { name: props.auth.name, time: now })
  } else {
    const code = res.data.reason || res.data.error || 'rejected'
    error.value = reasonLabels[code] || ('Отметка отклонена: ' + code)
  }
}

onMounted(() => {
  if (!props.auth?.has_active_device && !deviceId.value) {
    bindDevice()
  }
})

onUnmounted(stopCamera)
</script>

<style scoped>
.student {
  display: flex;
  flex-direction: column;
  gap: 24px;
  max-width: 640px;
}

.bind-box,
.scan-card {
  background: #F4F6FB;
  padding: 24px;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.scan-title {
  margin: 0;
  font-size: 22px;
  font-weight: 400;
  color: #081B47;
}

.scan-sub {
  margin: 0;
  font-size: 14px;
  color: rgba(8, 27, 71, 0.64);
}

.lesson-card {
  background: #F4F6FB;
  padding: 20px 24px;
}

.tag {
  font-size: 12px;
  text-transform: uppercase;
  color: #0064FF;
  margin-bottom: 4px;
}

.title {
  margin: 0;
  font-size: 24px;
  font-weight: 400;
  color: #081B47;
}

.info {
  margin: 4px 0 0;
  font-size: 14px;
  color: rgba(8, 27, 71, 0.64);
}

.camera-box {
  background: #081B47;
  padding: 24px 16px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 18px;
}

.video-wrap {
  position: relative;
  width: 100%;
  max-width: 340px;
  aspect-ratio: 1 / 1;
  overflow: hidden;
  background: #000000;
}

.video {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.overlay-frame {
  position: absolute;
  inset: 28px;
  pointer-events: none;
}

.frame {
  width: 190px;
  height: 190px;
  position: relative;
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.hidden-canvas {
  display: none;
}

.c {
  position: absolute;
  width: 24px;
  height: 24px;
  border-color: #0064FF;
  border-style: solid;
  border-width: 0;
}

.c.tl { top: -2px; left: -2px; border-top-width: 4px; border-left-width: 4px; }
.c.tr { top: -2px; right: -2px; border-top-width: 4px; border-right-width: 4px; }
.c.bl { bottom: -2px; left: -2px; border-bottom-width: 4px; border-left-width: 4px; }
.c.br { bottom: -2px; right: -2px; border-bottom-width: 4px; border-right-width: 4px; }

.beam {
  position: absolute;
  left: 8px;
  right: 8px;
  height: 2px;
  background: #0064FF;
  animation: moveBeam 2.2s ease-in-out infinite;
}

@keyframes moveBeam {
  0% { top: 10%; }
  50% { top: 90%; }
  100% { top: 10%; }
}

.cam-err {
  margin: 0;
  font-size: 14px;
  color: #FFB3C1;
  text-align: center;
}

.cam-btns {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.manual-row {
  display: flex;
  gap: 8px;
}

.input {
  flex: 1;
  height: 44px;
  padding: 0 12px;
  font-size: 15px;
  font-family: inherit;
  background: #FFFFFF;
  border: 1px solid rgba(16, 25, 108, 0.2);
  border-radius: 4px;
}

.btn-blue {
  padding: 12px 20px;
  font-size: 16px;
  color: #FFFFFF;
  background: #0064FF;
  border: 0;
  border-radius: 4px;
  cursor: pointer;
}

.btn-stop {
  padding: 12px 20px;
  font-size: 16px;
  color: #FFFFFF;
  background: #FF2D55;
  border: 0;
  border-radius: 4px;
  cursor: pointer;
}

.btn-outline {
  padding: 10px 16px;
  font-size: 15px;
  color: #0064FF;
  background: #FFFFFF;
  border: 1px solid #0064FF;
  border-radius: 4px;
  cursor: pointer;
}

.err-text {
  margin: 0;
  font-size: 14px;
  color: #FF2D55;
}

.done-box {
  background: #F4F6FB;
  border-left: 4px solid #82CF67;
  padding: 24px;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 12px;
}

.done-title {
  font-size: 22px;
  color: #216E2C;
}

.done-text {
  margin: 0;
  font-size: 16px;
  color: #081B47;
}
</style>
