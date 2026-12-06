<template>
  <teleport to="body">
    <transition name="fade">
      <div v-if="open" class="bg-dark" @click="$emit('close')" />
    </transition>

    <transition name="slide">
      <aside v-if="open" class="drawer">
        <div class="top">
          <h2 class="title">Уведомления</h2>
          <button type="button" class="close-btn" @click="$emit('close')">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
              <path d="M19 6.41 17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12 19 6.41z" />
            </svg>
          </button>
        </div>

        <label class="toggle">
          <input v-model="popups" type="checkbox" class="check" />
          <span class="track">
            <span class="dot" />
          </span>
          <span class="toggle-text">Отображать всплывающие окна уведомлений</span>
        </label>

        <button type="button" class="clear-btn" @click="$emit('clear')">
          Удалить все ненужные уведомления
        </button>

        <div class="list">
          <div
            v-for="item in list"
            :key="item.id"
            class="item"
            :class="{ unread: item.unread }"
          >
            <div class="date-row">
              <span>{{ item.datetime }}</span>
              <span v-if="item.unread" class="red-dot" />
            </div>
            <h3 class="item-title">{{ item.title }}</h3>
            <p class="item-text">{{ item.body }}</p>
          </div>

          <p v-if="list.length === 0" class="empty">Новых уведомлений нет</p>
        </div>
      </aside>
    </transition>
  </teleport>
</template>

<script setup>
import { ref } from 'vue'

defineProps({
  open: Boolean,
  list: Array
})

defineEmits(['close', 'clear'])

const popups = ref(true)
</script>

<style scoped>
.bg-dark {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.5);
  z-index: 1200;
}

.drawer {
  position: fixed;
  top: 0;
  right: 0;
  width: 432px;
  max-width: 100vw;
  height: 100vh;
  background: #FFFFFF;
  box-shadow: 0px 0px 10px -2px rgba(0, 0, 0, 0.5);
  z-index: 1300;
  display: flex;
  flex-direction: column;
  padding: 24px;
  overflow-y: auto;
}

.top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 20px;
}

.title {
  margin: 0;
  font-size: 28px;
  font-weight: 400;
  color: #081B47;
}

.close-btn {
  width: 36px;
  height: 36px;
  border: 0;
  border-radius: 50%;
  background: transparent;
  color: #081B47;
  cursor: pointer;
}

.close-btn:hover {
  background: rgba(8, 27, 71, 0.06);
}

.toggle {
  display: flex;
  align-items: center;
  gap: 12px;
  cursor: pointer;
  margin-bottom: 16px;
}

.check {
  display: none;
}

.track {
  width: 38px;
  height: 20px;
  border-radius: 10px;
  background: #C5CBDD;
  position: relative;
  flex-shrink: 0;
  transition: 0.15s;
}

.dot {
  position: absolute;
  top: 2px;
  left: 2px;
  width: 16px;
  height: 16px;
  border-radius: 50%;
  background: #FFFFFF;
  transition: 0.15s;
}

.check:checked + .track {
  background: #0064FF;
}

.check:checked + .track .dot {
  transform: translateX(18px);
}

.toggle-text {
  font-size: 15px;
  color: #081B47;
}

.clear-btn {
  align-self: flex-start;
  background: transparent;
  border: 0;
  padding: 0;
  margin-bottom: 20px;
  font-size: 15px;
  color: #0064FF;
  cursor: pointer;
}

.clear-btn:hover {
  text-decoration: underline;
}

.list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.item {
  padding: 16px;
  border-bottom: 1px solid #C5CBDD;
}

.item.unread {
  animation: boxShadowAnimation 3s linear forwards;
}

.date-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-size: 14px;
  color: rgba(8, 27, 71, 0.64);
  margin-bottom: 8px;
}

.red-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #FF2D55;
  animation: opacityAnimation 3s linear forwards;
}

.item-title {
  margin: 0 0 10px;
  font-size: 18px;
  font-weight: 500;
  color: #081B47;
}

.item-text {
  margin: 0;
  font-size: 15px;
  line-height: 1.45;
  white-space: pre-line;
}

.empty {
  color: rgba(8, 27, 71, 0.64);
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.22s;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

.slide-enter-active,
.slide-leave-active {
  transition: transform 0.22s ease;
}

.slide-enter-from,
.slide-leave-to {
  transform: translateX(100%);
}
</style>
