<template>
  <div class="teacher">
    <div class="top-bar">
      <div class="field">
        <label class="label">Занятие ({{ auth.name }})</label>
        <select
          v-if="lessons.length"
          class="select"
          :value="selectedId"
          @change="selectLesson(Number($event.target.value))"
        >
          <option v-for="item in lessons" :key="item.id" :value="item.id">
            {{ item.subject }} · {{ item.group }} · Ауд. {{ item.room }} ({{ formatRange(item) }})
          </option>
        </select>
        <span v-else class="empty-msg">Загрузка занятий...</span>
      </div>

      <div class="count-box">
        Отмечено: <strong>{{ presentCount }} из {{ students.length }}</strong>
      </div>
    </div>

    <div class="grid">
      <div class="left">
        <QrBox
          :active="qrState.active"
          :token="qrState.token"
          :seconds="qrState.expiresIn"
          @refresh="loadQr"
        />
      </div>

      <div class="right">
        <div class="list-head">
          <div>
            <h2 class="list-title">Группа {{ currentLesson?.group || '' }}</h2>
            <p class="list-sub">
              {{ currentLesson?.subject || '' }} · Ауд. {{ currentLesson?.room || '' }}
            </p>
          </div>
          <button type="button" class="btn-outline" @click="downloadCsv">
            Выгрузить CSV
          </button>
        </div>

        <div class="table-wrap">
          <table class="table">
            <thead>
              <tr>
                <th>Студент</th>
                <th>Статус</th>
                <th>Время</th>
                <th>Ручная отметка</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="st in students" :key="st.id">
                <td class="st-name">{{ st.name }}</td>
                <td>
                  <span v-if="st.present" class="pill ok">
                    Присутствует{{ st.by === 'Вручную' ? ' (вручную)' : '' }}
                  </span>
                  <span v-else class="pill off">Не отмечен</span>
                </td>
                <td class="time-cell">{{ st.time || '-' }}</td>
                <td>
                  <button
                    type="button"
                    class="mark-btn"
                    :class="st.present ? 'remove' : 'add'"
                    @click="$emit('toggle-manual', st.id)"
                  >
                    {{ st.present ? 'Снять отметку' : 'Отметить' }}
                  </button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, watch, onMounted, onUnmounted } from 'vue'
import QrBox from '@/components/QrBox.vue'
import {
  apiGetTeacherLessons,
  apiGetLessonQr,
  apiGetLessonMarks
} from '@/api/backend'

const props = defineProps({
  auth: Object,
  students: Array
})

const emit = defineEmits(['toggle-manual', 'qr-updated', 'log'])

const lessons = ref([])
const selectedId = ref(null)

const qrState = ref({
  active: false,
  token: '',
  checkpoint: null,
  expiresIn: 10,
  serverTime: ''
})

let pollTimer = null

const currentLesson = computed(() => {
  return lessons.value.find((l) => l.id === selectedId.value) || lessons.value[0] || null
})

const presentCount = computed(() => props.students.filter((s) => s.present).length)

function formatRange(item) {
  const s = new Date(item.starts_at).toTimeString().slice(0, 5)
  const e = new Date(item.ends_at).toTimeString().slice(0, 5)
  return s + ' - ' + e
}

async function loadLessons() {
  if (!props.auth?.token) return
  const res = await apiGetTeacherLessons(props.auth.token)
  emit('log', { action: 'GET /api/teacher/lessons', status: res.status, data: res.data })
  if (res.ok && Array.isArray(res.data)) {
    lessons.value = res.data
    if (lessons.value.length && !selectedId.value) {
      selectedId.value = lessons.value[0].id
    }
    await loadQr()
    startPolling()
  }
}

async function loadQr() {
  if (!props.auth?.token || !selectedId.value) return
  const res = await apiGetLessonQr(props.auth.token, selectedId.value)
  if (res.ok) {
    qrState.value = {
      active: Boolean(res.data.active),
      token: res.data.token || '',
      checkpoint: res.data.checkpoint ?? null,
      expiresIn: res.data.expires_in ?? 10,
      serverTime: res.data.server_time || ''
    }
    emit('qr-updated', {
      lesson: currentLesson.value,
      ...qrState.value
    })
  }
}

function selectLesson(id) {
  selectedId.value = id
  loadQr()
}

function startPolling() {
  stopPolling()
  pollTimer = setInterval(() => {
    if (qrState.value.active && qrState.value.expiresIn > 1) {
      qrState.value.expiresIn -= 1
    } else {
      loadQr()
    }
  }, 1000)
}

function stopPolling() {
  if (pollTimer) {
    clearInterval(pollTimer)
    pollTimer = null
  }
}

function downloadCsv() {
  const head = ['Студент', 'Статус', 'Способ', 'Время']
  const rows = props.students.map((s) => [
    s.name,
    s.present ? 'Присутствует' : 'Отсутствует',
    s.by || '-',
    s.time || '-'
  ])
  const text = '\uFEFF' + [head, ...rows].map((line) => line.join(';')).join('\n')
  const blob = new Blob([text], { type: 'text/csv;charset=utf-8;' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = 'attendance_' + (currentLesson.value?.group || 'group') + '.csv'
  a.click()
  URL.revokeObjectURL(url)
}

watch(() => props.auth?.token, () => {
  selectedId.value = null
  loadLessons()
})

onMounted(loadLessons)
onUnmounted(stopPolling)
</script>

<style scoped>
.teacher {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.top-bar {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 16px;
  background: #F4F6FB;
  padding: 20px;
}

.field {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.label {
  font-size: 14px;
  color: rgba(8, 27, 71, 0.64);
}

.select {
  height: 44px;
  padding: 0 12px;
  font-size: 16px;
  font-family: inherit;
  color: #081B47;
  background: #FFFFFF;
  border: 1px solid rgba(16, 25, 108, 0.2);
  border-radius: 4px;
  min-width: 340px;
}

.count-box {
  font-size: 18px;
  color: #081B47;
  padding-bottom: 8px;
}

.grid {
  display: grid;
  grid-template-columns: 340px 1fr;
  gap: 24px;
  align-items: start;
}

.right {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.list-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  flex-wrap: wrap;
}

.list-title {
  margin: 0;
  font-size: 24px;
  font-weight: 400;
  color: #081B47;
}

.list-sub {
  margin: 4px 0 0;
  font-size: 14px;
  color: rgba(8, 27, 71, 0.64);
}

.btn-outline {
  padding: 10px 16px;
  font-size: 15px;
  color: #0064FF;
  background: transparent;
  border: 1px solid #0064FF;
  border-radius: 4px;
  cursor: pointer;
}

.table-wrap {
  width: 100%;
  overflow-x: auto;
  background: #F4F6FB;
}

.table {
  width: 100%;
  border-collapse: collapse;
  font-size: 16px;
}

.table th {
  text-align: left;
  padding: 14px 16px;
  font-weight: 500;
  font-size: 14px;
  color: rgba(8, 27, 71, 0.64);
  border-bottom: 1px solid rgba(8, 27, 71, 0.16);
}

.table td {
  padding: 14px 16px;
  border-bottom: 1px solid rgba(8, 27, 71, 0.08);
}

.st-name {
  font-weight: 500;
  color: #081B47;
}

.time-cell {
  color: rgba(8, 27, 71, 0.64);
}

.pill {
  display: inline-block;
  padding: 4px 10px;
  border-radius: 4px;
  font-size: 14px;
}

.pill.ok {
  background: rgba(130, 207, 103, 0.25);
  color: #216E2C;
}

.pill.off {
  background: rgba(8, 27, 71, 0.08);
  color: rgba(8, 27, 71, 0.64);
}

.mark-btn {
  padding: 8px 14px;
  font-size: 14px;
  border-radius: 4px;
  cursor: pointer;
}

.mark-btn.add {
  color: #FFFFFF;
  background: #0064FF;
  border: 0;
}

.mark-btn.remove {
  color: #081B47;
  background: #FFFFFF;
  border: 1px solid rgba(16, 25, 108, 0.2);
}

@media (max-width: 960px) {
  .grid {
    grid-template-columns: 1fr;
  }

  .select {
    min-width: unset;
    width: 100%;
  }
}
</style>
