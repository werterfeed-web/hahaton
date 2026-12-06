<template>
  <header class="header">
    <router-link to="/services" class="logo">
      <svg xmlns="http://www.w3.org/2000/svg" width="110" height="41" viewBox="0 0 110 41" fill="none">
        <path fill="#0064FF" d="M25.45.14H0v3.394h25.45V.141ZM0 10.319h25.45v3.393H0V10.32ZM32.706 40.863h-3.627V.14h40.019v3.282l-36.392.111v37.329Z" />
        <path fill="#0064FF" d="M39.96 40.86h3.627l.119-27.036 25.39-.056-.059-3.45-28.899.112-.178 30.43ZM90.742.083 65.41 40.917h4.281L95.023.083h-4.281ZM79.444 40.917 104.776.083h4.281L83.725 40.917h-4.28Z" />
      </svg>
      <span class="logo-text">
        <span>тольяттинский</span>
        <span>государственный</span>
        <span>университет</span>
      </span>
    </router-link>

    <button type="button" class="burger" @click="menuOpen = !menuOpen">
      <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
        <path v-if="!menuOpen" d="M3 6h18v2H3V6zm0 5h18v2H3v-2zm0 5h18v2H3v-2z" />
        <path v-else d="M19 6.41 17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12 19 6.41z" />
      </svg>
    </button>

    <nav class="menu" :class="{ open: menuOpen }">
      <router-link
        v-for="item in links"
        :key="item.to"
        :to="item.to"
        class="menu-link"
        :class="{ active: route.path === item.to }"
        @click="menuOpen = false"
      >
        {{ item.label }}
      </router-link>
    </nav>

    <div class="user-box">
      <button type="button" class="icon-btn bell" @click="$emit('open-notifs')">
        <svg xmlns="http://www.w3.org/2000/svg" width="21" height="24" viewBox="0 0 21 24" fill="none">
          <path fill="#081B47" d="M10.5 23.5c1.38 0 2.5-1.12 2.5-2.5H8c0 1.38 1.12 2.5 2.5 2.5Zm7.5-7.5v-6.25c0-3.84-2.05-7.05-5.62-7.9V1c0-.83-.67-1.5-1.5-1.5h-.76c-.83 0-1.5.67-1.5 1.5v.85C5.05 2.7 3 5.9 3 9.75V16l-2.5 2.5V20h20v-1.5L18 16Z" />
        </svg>
        <span v-if="count > 0" class="badge">{{ count }}</span>
      </button>

      <button type="button" class="profile-btn" @click="$emit('open-login')">
        <span class="avatar">
          <svg viewBox="0 0 40 40" width="40" height="40" fill="none">
            <circle cx="20" cy="20" r="20" fill="#E3E6EE" />
            <circle cx="20" cy="14" r="6" fill="#A9B1C3" />
            <path d="M9.5 32.5C11 26.8 15 24 20 24s9 2.8 10.5 8.5" fill="#A9B1C3" />
          </svg>
        </span>
        <span class="username">{{ shortName }}</span>
      </button>

      <button
        type="button"
        class="icon-btn logout"
        :title="auth?.token ? 'Выйти / сменить аккаунт' : 'Войти в систему'"
        @click="auth?.token ? $emit('exit') : $emit('open-login')"
      >
        <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="#0064FF">
          <path d="m17 7-1.41 1.41L18.17 11H8v2h10.17l-2.58 2.58L17 17l5-5zM4 5h8V3H4c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h8v-2H4V5z" />
        </svg>
      </button>
    </div>
  </header>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRoute } from 'vue-router'
import { menuLinks } from '@/data/servicesData'

const props = defineProps({
  auth: Object,
  count: Number
})

defineEmits(['open-notifs', 'open-login', 'exit'])

const route = useRoute()
const links = menuLinks
const menuOpen = ref(false)

const shortName = computed(() => {
  if (!props.auth?.token) return 'Войти'
  const parts = (props.auth.name || '').trim().split(/\s+/)
  return parts[1] || parts[0] || 'Профиль'
})
</script>

<style scoped>
.header {
  width: 100%;
  min-height: 49px;
  display: grid;
  gap: 16px;
  grid-template-columns: 348px 1fr auto;
  grid-template-areas: 'logo routes user';
  align-items: center;
}

.logo {
  grid-area: logo;
  display: inline-flex;
  align-items: center;
  gap: 12px;
  height: 49px;
}

.logo-text {
  display: flex;
  flex-direction: column;
  font-size: 13.5px;
  font-weight: 500;
  line-height: 1.12;
  color: #081B47;
}

.burger {
  display: none;
  background: transparent;
  border: 0;
  padding: 8px;
  color: #081B47;
  cursor: pointer;
}

.menu {
  grid-area: routes;
  display: flex;
  align-items: center;
  gap: 40px;
  min-height: 49px;
}

.menu-link {
  font-size: 18px;
  line-height: 1.44;
  color: #0064FF;
  white-space: nowrap;
}

.menu-link:hover {
  text-decoration: underline;
}

.menu-link.active {
  cursor: default;
}

.menu-link.active:hover {
  text-decoration: none;
}

.user-box {
  grid-area: user;
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 8px;
  height: 49px;
}

.icon-btn {
  position: relative;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  border: 0;
  background: transparent;
  border-radius: 50%;
  cursor: pointer;
  transition: background 0.15s;
}

.icon-btn:hover {
  background: rgba(8, 27, 71, 0.05);
}

.bell {
  width: 37px;
  height: 40px;
}

.badge {
  position: absolute;
  top: -1px;
  right: -2px;
  min-width: 20px;
  height: 20px;
  padding: 0 5px;
  border-radius: 10px;
  background: #FF2D55;
  color: #FFFFFF;
  font-size: 12px;
  font-weight: 500;
  line-height: 20px;
  text-align: center;
}

.profile-btn {
  display: inline-flex;
  align-items: center;
  gap: 14px;
  margin-left: 8px;
  margin-right: 4px;
  padding: 0;
  border: 0;
  background: transparent;
  cursor: pointer;
}

.avatar {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  overflow: hidden;
  display: inline-flex;
}

.username {
  font-size: 18px;
  line-height: 1.44;
  color: #0064FF;
}

.profile-btn:hover .username {
  text-decoration: underline;
}

.logout {
  width: 36px;
  height: 36px;
}

@media (max-width: 1199px) {
  .header {
    grid-template-columns: 1fr auto;
    grid-template-areas:
      'logo user'
      'routes routes';
  }

  .menu {
    gap: 28px;
    flex-wrap: wrap;
  }
}

@media (max-width: 899px) {
  .header {
    min-height: 60px;
    padding-top: 12px;
    grid-template-columns: 1fr auto auto;
    grid-template-areas:
      'logo user burger'
      'routes routes routes';
  }

  .logo-text {
    display: none;
  }

  .username {
    font-size: 15px;
  }

  .burger {
    grid-area: burger;
    display: inline-flex;
  }

  .menu {
    display: none;
    flex-direction: column;
    align-items: flex-start;
    gap: 12px;
    padding: 8px 0 12px;
    border-bottom: 1px solid rgba(8, 27, 71, 0.16);
  }

  .menu.open {
    display: flex;
  }

  .menu-link {
    font-size: 14px;
  }
}
</style>
