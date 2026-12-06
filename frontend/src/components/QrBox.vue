<template>
  <div class="qr-card" :class="{ full: fullScreen }">
    <div class="qr-top">
      <span class="qr-label">QR-код для отметки</span>
      <span v-if="active" class="qr-timer" :class="{ low: seconds <= 3 }">
        {{ seconds }} сек
      </span>
    </div>

    <div v-if="active && qrImg" class="qr-frame">
      <img
        :src="qrImg"
        alt="QR"
        class="qr-img"
        :class="{ big: fullScreen }"
      />
    </div>

    <div v-else class="inactive-box">
      <p class="inactive-text">Окно отметки сейчас неактивно</p>
      <p class="inactive-sub">
        QR появляется во время контрольного окна занятия. В демо-режиме время можно сдвинуть во вкладке «Для разработчика».
      </p>
    </div>

    <div v-if="active" class="bar-wrap">
      <div class="bar-fill" :style="{ width: (seconds / 10) * 100 + '%' }" />
    </div>

    <div class="qr-actions">
      <button type="button" class="btn-blue" @click="$emit('refresh')">
        Обновить QR
      </button>
      <button v-if="active" type="button" class="btn-outline" @click="fullScreen = !fullScreen">
        {{ fullScreen ? 'Свернуть' : 'На весь экран' }}
      </button>
    </div>
  </div>
</template>

<script setup>
import { ref, watch, onMounted } from 'vue'
import QRCode from 'qrcode'

const props = defineProps({
  active: Boolean,
  token: String,
  seconds: Number
})

defineEmits(['refresh'])

const fullScreen = ref(false)
const qrImg = ref('')

async function drawQr() {
  if (!props.active || !props.token) {
    qrImg.value = ''
    return
  }
  qrImg.value = await QRCode.toDataURL(props.token, {
    width: 340,
    margin: 1,
    color: {
      dark: '#081B47',
      light: '#FFFFFF'
    }
  })
}

watch(() => [props.active, props.token], drawQr)
onMounted(drawQr)
</script>

<style scoped>
.qr-card {
  background: #F4F6FB;
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.qr-card.full {
  position: fixed;
  inset: 0;
  z-index: 2000;
  background: #FFFFFF;
  align-items: center;
  justify-content: center;
  padding: 32px;
}

.qr-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  width: 100%;
  max-width: 340px;
}

.qr-label {
  font-size: 20px;
  color: #081B47;
}

.qr-timer {
  font-size: 16px;
  font-weight: 500;
  color: #0064FF;
}

.qr-timer.low {
  color: #FF2D55;
}

.qr-frame {
  background: #FFFFFF;
  padding: 16px;
  border: 1px solid rgba(16, 25, 108, 0.2);
  display: flex;
  align-items: center;
  justify-content: center;
  align-self: center;
}

.qr-img {
  width: 220px;
  height: 220px;
  display: block;
}

.qr-img.big {
  width: 340px;
  height: 340px;
}

.inactive-box {
  background: #FFFFFF;
  border: 1px dashed rgba(8, 27, 71, 0.25);
  padding: 24px 16px;
  text-align: center;
}

.inactive-text {
  margin: 0 0 6px;
  font-size: 16px;
  font-weight: 500;
  color: #081B47;
}

.inactive-sub {
  margin: 0;
  font-size: 13px;
  line-height: 1.4;
  color: rgba(8, 27, 71, 0.64);
}

.bar-wrap {
  width: 100%;
  max-width: 340px;
  height: 6px;
  background: rgba(8, 27, 71, 0.12);
}

.bar-fill {
  height: 100%;
  background: #0064FF;
  transition: width 1s linear;
}

.qr-actions {
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
}

.btn-blue {
  padding: 10px 16px;
  font-size: 16px;
  color: #FFFFFF;
  background: #0064FF;
  border: 0;
  border-radius: 4px;
  cursor: pointer;
}

.btn-blue:hover {
  opacity: 0.9;
}

.btn-outline {
  padding: 10px 16px;
  font-size: 16px;
  color: #0064FF;
  background: transparent;
  border: 1px solid #0064FF;
  border-radius: 4px;
  cursor: pointer;
}

.btn-outline:hover {
  background: rgba(0, 100, 255, 0.08);
}
</style>
