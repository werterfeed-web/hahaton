
<script setup>
import { ref, onMounted, onUnmounted } from "vue"
import axios from "axios"
import QrcodeVue from "qrcode.vue"

const props = defineProps({
  lessonId: {
    type: [Number, String],
    required: true
  }
})

const token = ref("")
const checkpoint = ref(null)
const active = ref(false)
const loading = ref(false)
const error = ref("")

const expiresIn = ref(0)

let refreshTimer = null
let countdownTimer = null

async function loadQrCode() {
  try {
    loading.value = true
    error.value = ""

    const response = await axios.get(
      `/api/teacher/lessons/${props.lessonId}/qr`
    )

    const data = response.data

    active.value = data.active

    if (data.active) {
      token.value = data.token
      checkpoint.value = data.checkpoint
      expiresIn.value = data.expires_in
    } else {
      token.value = ""
      checkpoint.value = null
      expiresIn.value = 0
    }
  } catch (e) {
    error.value = "Не удалось получить QR-код"
    active.value = false
    token.value = ""
  } finally {
    loading.value = false
  }
}

function startCountdown() {
  countdownTimer = setInterval(() => {
    if (expiresIn.value > 0) {
      expiresIn.value--
    }
  }, 1000)
}

onMounted(() => {
  loadQrCode()

  // Обновляем данные каждые 1,5 секунды.
  refreshTimer = setInterval(loadQrCode, 1500)

  startCountdown()
})

onUnmounted(() => {
  clearInterval(refreshTimer)
  clearInterval(countdownTimer)
})
</script>

<template>
  <section class="qr-container">
    <h2>QR-код занятия</h2>

    <p v-if="loading && !token">
      Загрузка...
    </p>

    <p v-else-if="error">
      {{ error }}
    </p>

    <p v-else-if="!active">
      Сейчас нет активной контрольной точки.
    </p>

    <div v-else class="qr-content">
      <h3>Контрольная точка №{{ checkpoint }}</h3>

      <QrcodeVue
        :value="token"
        :size="240"
        level="M"
      />

      <p>
        QR-код обновится через
        {{ expiresIn }} сек.
      </p>
    </div>
  </section>
</template>

<style scoped>
.qr-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 20px;
  padding: 24px;
}

.qr-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 16px;
}

.qr-content canvas,
.qr-content svg {
  max-width: 100%;
}
</style>
