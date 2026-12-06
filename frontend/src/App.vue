<template>
  <div class="wrapper">
    <div class="page-box">
      <AppHeader
        :auth="auth"
        :count="newCount"
        @open-notifs="showDrawer = true"
        @open-login="showLogin = true"
        @exit="onExit"
      />

      <router-view
        :data="data"
        :auth="auth"
        @open-login="showLogin = true"
      />
    </div>

    <AppFooter />

    <NotificationDrawer
      :open="showDrawer"
      :list="data.notifications"
      @close="showDrawer = false"
      @clear="clearNotifs"
    />

    <LoginModal
      :open="showLogin"
      @close="showLogin = false"
      @success="onLoginSuccess"
    />
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import AppHeader from '@/components/AppHeader.vue'
import AppFooter from '@/components/AppFooter.vue'
import NotificationDrawer from '@/components/NotificationDrawer.vue'
import LoginModal from '@/components/LoginModal.vue'
import { startData } from '@/data/servicesData'
import { apiLogout } from '@/api/backend'

const showDrawer = ref(false)
const showLogin = ref(false)
const data = ref(startData)

function loadAuth() {
  try {
    const raw = localStorage.getItem('tsu_auth')
    return raw ? JSON.parse(raw) : { token: '', name: '', role: '', has_active_device: false }
  } catch (e) {
    return { token: '', name: '', role: '', has_active_device: false }
  }
}

const auth = ref(loadAuth())

const newCount = computed(() => {
  return data.value.notifications.filter((n) => n.unread).length
})

function clearNotifs() {
  data.value.notifications = []
}

function onLoginSuccess(payload) {
  auth.value = {
    token: payload.token || '',
    name: payload.name || '',
    role: payload.role || '',
    has_active_device: Boolean(payload.has_active_device)
  }
  localStorage.setItem('tsu_auth', JSON.stringify(auth.value))
}

async function onExit() {
  if (auth.value.token) {
    try {
      await apiLogout(auth.value.token)
    } catch (e) {
      console.log(e)
    }
  }
  auth.value = { token: '', name: '', role: '', has_active_device: false }
  localStorage.removeItem('tsu_auth')
  showLogin.value = true
}
</script>
