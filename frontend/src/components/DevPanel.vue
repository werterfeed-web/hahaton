<template>
  <div class="dev">
    <div class="top-grid">
      <div class="box">
        <h3 class="box-title">Демо-часы бэкенда (/api/demo/*)</h3>
        <div class="rows">
          <div class="row">
            <span class="k">Время сервера:</span>
            <span class="v blue">{{ clockText }}</span>
          </div>
          <div class="row">
            <span class="k">Активный QR-токен:</span>
            <span class="v">{{ qrInfo.token || 'нет' }}</span>
          </div>
          <div class="row">
            <span class="k">Окно / Checkpoint:</span>
            <span class="v">{{ qrInfo.active ? 'Активно (' + qrInfo.checkpoint + ')' : 'Неактивно' }}</span>
          </div>
          <div class="row">
            <span class="k">Device ID (localStorage):</span>
            <span class="v">{{ storedDeviceId || 'не привязано' }}</span>
          </div>
        </div>

        <div class="btns">
          <button type="button" class="btn-outline" @click="loadClock">Обновить часы</button>
          <button type="button" class="btn-blue" @click="advance(5)">+5 мин</button>
          <button type="button" class="btn-blue" @click="advance(15)">+15 мин</button>
          <button type="button" class="btn-blue" @click="advance(30)">+30 мин</button>
          <button type="button" class="btn-red" @click="resetClock">Сбросить часы</button>
        </div>
        <p v-if="clockErr" class="err">{{ clockErr }}</p>
      </div>

      <div class="box">
        <h3 class="box-title">Настройки демо-сети (demo_in_network)</h3>
        <p class="sub">
          Передаётся в POST /api/marks, если на бэкенде включён DEMO_MODE=1.
        </p>

        <div class="net-btns">
          <button
            type="button"
            class="net-btn"
            :class="{ active: demoInNetwork === null }"
            @click="$emit('set-network', null)"
          >
            По IP сервера (авто)
          </button>
          <button
            type="button"
            class="net-btn"
            :class="{ active: demoInNetwork === true }"
            @click="$emit('set-network', true)"
          >
            В сети ТГУ (true)
          </button>
          <button
            type="button"
            class="net-btn"
            :class="{ active: demoInNetwork === false }"
            @click="$emit('set-network', false)"
          >
            Вне сети ТГУ (false)
          </button>
        </div>

        <button type="button" class="btn-outline" @click="clearLocalDevice">
          Сбросить локальный ключ устройства
        </button>
      </div>
    </div>

    <div class="box">
      <div class="log-head">
        <h3 class="box-title">Лог запросов к бэкенду</h3>
        <button type="button" class="clear-btn" @click="$emit('clear-logs')">Очистить</button>
      </div>

      <div class="log-list">
        <div v-for="item in logs" :key="item.id" class="log-item">
          <div class="log-top">
            <strong>{{ item.action }}</strong>
            <span class="code" :class="item.status >= 200 && item.status < 300 ? 'ok' : 'bad'">
              HTTP {{ item.status }}
            </span>
          </div>
          <pre class="log-json">{{ JSON.stringify(item.data, null, 2) }}</pre>
        </div>
        <p v-if="!logs.length" class="sub">Запросов пока нет</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { apiDemoClock, apiDemoAdvance, apiDemoReset } from '@/api/backend'

defineProps({
  qrInfo: Object,
  demoInNetwork: {
    type: Boolean,
    default: null
  },
  logs: Array
})

const emit = defineEmits(['set-network', 'clear-logs', 'log'])

const clockText = ref('не загружено')
const clockErr = ref('')
const storedDeviceId = ref(localStorage.getItem('tsu_device_id') || '')

async function loadClock() {
  clockErr.value = ''
  try {
    const res = await apiDemoClock()
    emit('log', { action: 'GET /api/demo/clock', status: res.status, data: res.data })
    if (res.ok && res.data.now) {
      clockText.value = res.data.now
    } else if (res.status === 403) {
      clockErr.value = 'DEMO_MODE выключен на бэкенде (403 Forbidden)'
    }
  } catch (e) {
    clockErr.value = 'Бэкенд недоступен (localhost:3000)'
  }
}

async function advance(min) {
  clockErr.value = ''
  const res = await apiDemoAdvance(min)
  emit('log', { action: 'POST /api/demo/advance (+' + min + 'm)', status: res.status, data: res.data })
  if (res.ok && res.data.now) {
    clockText.value = res.data.now
  } else {
    clockErr.value = 'Ошибка сдвига часов (HTTP ' + res.status + ')'
  }
}

async function resetClock() {
  clockErr.value = ''
  const res = await apiDemoReset()
  emit('log', { action: 'POST /api/demo/reset', status: res.status, data: res.data })
  if (res.ok && res.data.now) {
    clockText.value = res.data.now
  } else {
    clockErr.value = 'Ошибка сброса часов (HTTP ' + res.status + ')'
  }
}

function clearLocalDevice() {
  localStorage.removeItem('tsu_device_id')
  localStorage.removeItem('tsu_device_priv_jwk')
  storedDeviceId.value = ''
}

onMounted(loadClock)
</script>

<style scoped>
.dev {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.top-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 24px;
}

.box {
  background: #F4F6FB;
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.box-title {
  margin: 0;
  font-size: 20px;
  font-weight: 400;
  color: #081B47;
}

.sub {
  margin: 0;
  font-size: 14px;
  color: rgba(8, 27, 71, 0.64);
}

.rows {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.row {
  display: flex;
  justify-content: space-between;
  gap: 12px;
  padding: 10px 12px;
  background: #FFFFFF;
  font-size: 14px;
}

.k {
  color: rgba(8, 27, 71, 0.64);
}

.v {
  font-weight: 500;
  color: #081B47;
  word-break: break-all;
}

.v.blue {
  color: #0064FF;
}

.btns,
.net-btns {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.btn-blue {
  padding: 9px 14px;
  font-size: 14px;
  color: #FFFFFF;
  background: #0064FF;
  border: 0;
  border-radius: 4px;
  cursor: pointer;
}

.btn-outline {
  padding: 9px 14px;
  font-size: 14px;
  color: #0064FF;
  background: #FFFFFF;
  border: 1px solid #0064FF;
  border-radius: 4px;
  cursor: pointer;
  align-self: flex-start;
}

.btn-red {
  padding: 9px 14px;
  font-size: 14px;
  color: #FFFFFF;
  background: #FF2D55;
  border: 0;
  border-radius: 4px;
  cursor: pointer;
}

.net-btn {
  padding: 10px 14px;
  font-size: 14px;
  color: #081B47;
  background: #FFFFFF;
  border: 1px solid rgba(16, 25, 108, 0.2);
  border-radius: 4px;
  cursor: pointer;
}

.net-btn.active {
  color: #FFFFFF;
  background: #0064FF;
  border-color: #0064FF;
}

.err {
  margin: 0;
  font-size: 14px;
  color: #FF2D55;
}

.log-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.clear-btn {
  background: transparent;
  border: 0;
  color: #0064FF;
  font-size: 14px;
  cursor: pointer;
}

.log-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.log-item {
  background: #FFFFFF;
  padding: 12px 14px;
}

.log-top {
  display: flex;
  justify-content: space-between;
  font-size: 14px;
  margin-bottom: 6px;
}

.code.ok {
  color: #216E2C;
}

.code.bad {
  color: #FF2D55;
}

.log-json {
  margin: 0;
  font-size: 12px;
  overflow-x: auto;
  color: #081B47;
}

@media (max-width: 900px) {
  .top-grid {
    grid-template-columns: 1fr;
  }
}
</style>
