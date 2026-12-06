<template>
  <teleport to="body">
    <div v-if="open" class="modal-bg" @click.self="$emit('close')">
      <div class="modal-card">
        <div class="modal-top">
          <h2 class="modal-title">Вход в личный кабинет ТГУ</h2>
          <button type="button" class="close-btn" @click="$emit('close')">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor">
              <path d="M19 6.41 17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12 19 6.41z" />
            </svg>
          </button>
        </div>

        <div class="role-row">
          <button
            type="button"
            class="role-btn"
            :class="{ active: role === 'teacher' }"
            @click="pickRole('teacher')"
          >
            Преподаватель
          </button>
          <button
            type="button"
            class="role-btn"
            :class="{ active: role === 'student' }"
            @click="pickRole('student')"
          >
            Студент
          </button>
        </div>

        <p class="hint">
          {{ role === 'teacher' ? 'Тест: teacher1 / demo123' : 'Тест: s001 .. s016 / demo123' }}
        </p>

        <form class="form" @submit.prevent="submit">
          <input v-model="login" type="text" class="input" placeholder="Логин" required />
          <input v-model="password" type="password" class="input" placeholder="Пароль" required />
          <p v-if="error" class="err">{{ error }}</p>
          <button type="submit" class="btn-blue" :disabled="loading">
            {{ loading ? 'Вход...' : 'Войти' }}
          </button>
        </form>
      </div>
    </div>
  </teleport>
</template>

<script setup>
import { ref } from 'vue'
import { apiLogin } from '@/api/backend'

defineProps({
  open: Boolean
})

const emit = defineEmits(['close', 'success'])

const role = ref('teacher')
const login = ref('teacher1')
const password = ref('demo123')
const loading = ref(false)
const error = ref('')

function pickRole(nextRole) {
  role.value = nextRole
  login.value = nextRole === 'teacher' ? 'teacher1' : 's001'
  password.value = 'demo123'
  error.value = ''
}

async function submit() {
  error.value = ''
  loading.value = true
  try {
    const res = await apiLogin(login.value, password.value, role.value)
    if (!res.ok) {
      error.value = 'Неверный логин или пароль'
      return
    }
    emit('success', res.data)
    emit('close')
  } catch (e) {
    error.value = 'Сервер недоступен'
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.modal-bg {
  position: fixed;
  inset: 0;
  background: rgba(8, 27, 71, 0.55);
  z-index: 2500;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 16px;
}

.modal-card {
  width: 100%;
  max-width: 420px;
  background: #FFFFFF;
  padding: 24px;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.modal-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.modal-title {
  margin: 0;
  font-size: 22px;
  font-weight: 400;
  color: #081B47;
}

.close-btn {
  border: 0;
  background: transparent;
  color: #081B47;
  cursor: pointer;
  padding: 4px;
}

.role-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
}

.role-btn {
  padding: 10px 12px;
  font-size: 15px;
  color: #081B47;
  background: #F4F6FB;
  border: 1px solid rgba(16, 25, 108, 0.2);
  border-radius: 4px;
  cursor: pointer;
}

.role-btn.active {
  color: #FFFFFF;
  background: #0064FF;
  border-color: #0064FF;
}

.hint {
  margin: 0;
  font-size: 13px;
  color: rgba(8, 27, 71, 0.64);
}

.form {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.input {
  height: 44px;
  padding: 0 12px;
  font-size: 16px;
  font-family: inherit;
  border: 1px solid rgba(16, 25, 108, 0.2);
  border-radius: 4px;
}

.err {
  margin: 0;
  font-size: 14px;
  color: #FF2D55;
}

.btn-blue {
  height: 44px;
  font-size: 16px;
  color: #FFFFFF;
  background: #0064FF;
  border: 0;
  border-radius: 4px;
  cursor: pointer;
}
</style>
