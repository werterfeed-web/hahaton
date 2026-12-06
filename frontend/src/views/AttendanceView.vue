<template>
  <div class="att-page">
    <nav class="crumbs">
      <router-link to="/stub/home" class="crumb-link">ГЛАВНАЯ</router-link>
      <span class="crumb-sep">/</span>
      <router-link to="/services" class="crumb-link">ВСЕ СЕРВИСЫ</router-link>
      <span class="crumb-sep">/</span>
      <span class="crumb-now">ПОСЕЩАЕМОСТЬ</span>
    </nav>

    <div class="title-row">
      <h1 class="main-title">Посещаемость</h1>

      <div v-if="auth?.role === 'teacher'" class="role-tabs">
        <button
          type="button"
          class="tab-btn"
          :class="{ active: teacherTab === 'main' }"
          @click="teacherTab = 'main'"
        >
          Журнал и QR
        </button>
        <button
          type="button"
          class="tab-btn"
          :class="{ active: teacherTab === 'dev' }"
          @click="teacherTab = 'dev'"
        >
          Для разработчика
        </button>
      </div>
    </div>

    <hr class="line" />

    <div v-if="!auth?.token" class="guest-box">
      <h2 class="guest-title">Войдите в личный кабинет</h2>
      <p class="guest-text">
        Авторизуйтесь через кнопку в правом верхнем углу шапки (или нажмите кнопку ниже).
        Преподавателю доступны QR, журнал и панель разработчика, студенту только сканер QR.
      </p>
      <button type="button" class="btn-blue" @click="$emit('open-login')">
        Войти в аккаунт
      </button>
    </div>

    <template v-else-if="auth.role === 'teacher'">
      <TeacherPanel
        v-if="teacherTab === 'main'"
        :auth="auth"
        :students="students"
        @toggle-manual="toggleManual"
        @qr-updated="qrInfo = $event"
        @log="addLog"
      />

      <DevPanel
        v-else
        :qr-info="qrInfo"
        :demo-in-network="demoInNetwork"
        :logs="logs"
        @set-network="demoInNetwork = $event"
        @clear-logs="logs = []"
        @log="addLog"
      />
    </template>

    <StudentPanel
      v-else
      :auth="auth"
      :demo-in-network="demoInNetwork"
      @scanned="onScanned"
      @log="addLog"
    />
  </div>
</template>

<script setup>
import { ref } from 'vue'
import TeacherPanel from '@/components/TeacherPanel.vue'
import StudentPanel from '@/components/StudentPanel.vue'
import DevPanel from '@/components/DevPanel.vue'

defineProps({
  auth: Object
})

defineEmits(['open-login'])

const teacherTab = ref('main')
const demoInNetwork = ref(null)
const logs = ref([])

const qrInfo = ref({
  active: false,
  token: '',
  checkpoint: null
})

const students = ref([
  { id: 1, name: 'Иванов Иван Иванович', present: false, by: '', time: '' },
  { id: 2, name: 'Петров Петр Сергеевич', present: false, by: '', time: '' },
  { id: 3, name: 'Сидоров Алексей Андреевич', present: false, by: '', time: '' },
  { id: 4, name: 'Смирнова Анна Викторовна', present: false, by: '', time: '' },
  { id: 5, name: 'Кузнецова Мария Олеговна', present: false, by: '', time: '' },
  { id: 6, name: 'Попов Дмитрий Александрович', present: false, by: '', time: '' },
  { id: 7, name: 'Васильева Елена Сергеевна', present: false, by: '', time: '' },
  { id: 8, name: 'Морозов Максим Игоревич', present: false, by: '', time: '' }
])

function addLog(entry) {
  logs.value.unshift({ id: Date.now() + Math.random(), ...entry })
}

function toggleManual(id) {
  const st = students.value.find((s) => s.id === id)
  if (!st) return
  if (st.present) {
    st.present = false
    st.by = ''
    st.time = ''
  } else {
    st.present = true
    st.by = 'Вручную'
    st.time = new Date().toTimeString().slice(0, 5)
  }
}

function onScanned(info) {
  const found = students.value.find((s) => s.name === info.name)
  if (found) {
    found.present = true
    found.by = 'QR'
    found.time = info.time
  } else {
    students.value.unshift({
      id: Date.now(),
      name: info.name,
      present: true,
      by: 'QR',
      time: info.time
    })
  }
}
</script>

<style scoped>
.att-page {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.crumbs {
  min-height: 26px;
  display: flex;
  align-items: center;
  gap: 8px;
}

.crumb-link {
  font-weight: 350;
  font-size: 12px;
  color: #0064FF;
  text-decoration: underline;
  text-underline-offset: 2px;
}

.crumb-sep {
  font-size: 14px;
  color: #081B47;
}

.crumb-now {
  font-weight: 350;
  font-size: 12px;
  color: #081B47;
}

.title-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  flex-wrap: wrap;
}

.main-title {
  margin: 0;
  font-weight: 400;
  font-size: 48px;
  line-height: 0.9;
  color: #081B47;
}

.role-tabs {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.tab-btn {
  padding: 10px 20px;
  font-size: 16px;
  color: #081B47;
  background: #F4F6FB;
  border: 1px solid rgba(16, 25, 108, 0.2);
  border-radius: 4px;
  cursor: pointer;
}

.tab-btn.active {
  color: #FFFFFF;
  background: #0064FF;
  border-color: #0064FF;
}

.guest-box {
  background: #F4F6FB;
  padding: 28px 24px;
  max-width: 600px;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 14px;
}

.guest-title {
  margin: 0;
  font-size: 24px;
  font-weight: 400;
  color: #081B47;
}

.guest-text {
  margin: 0;
  font-size: 16px;
  line-height: 1.45;
  color: rgba(8, 27, 71, 0.72);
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

@media (max-width: 899px) {
  .main-title {
    font-size: 32px;
  }
}

@media (max-width: 599px) {
  .main-title {
    font-size: 24px;
  }
}
</style>
