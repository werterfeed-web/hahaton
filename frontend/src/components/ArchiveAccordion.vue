<template>
  <div class="archive">
    <button type="button" class="archive-btn" @click="isOpen = !isOpen">
      <span class="archive-title">Архив использования сервисов</span>
      <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#0064FF">
        <path v-if="!isOpen" d="M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z" />
        <path v-else d="M19 13H5v-2h14v2z" />
      </svg>
    </button>

    <transition name="acc" @enter="openAnim" @after-enter="afterOpen" @leave="closeAnim">
      <div v-if="isOpen" class="archive-body">
        <div class="archive-grid">
          <div class="head-cell">Сервис:</div>
          <div class="head-cell">Дата:</div>

          <template v-for="row in list" :key="row.id">
            <router-link :to="row.to" class="row-link">{{ row.title }}</router-link>
            <div class="row-date">{{ row.date }}</div>
          </template>
        </div>
      </div>
    </transition>
  </div>
</template>

<script setup>
import { ref } from 'vue'

defineProps({
  list: Array
})

const isOpen = ref(false)

function openAnim(el) {
  el.style.height = '0'
  el.style.overflow = 'hidden'
  el.offsetHeight
  el.style.height = el.scrollHeight + 'px'
}

function afterOpen(el) {
  el.style.height = 'auto'
  el.style.overflow = ''
}

function closeAnim(el) {
  el.style.height = el.scrollHeight + 'px'
  el.style.overflow = 'hidden'
  el.offsetHeight
  el.style.height = '0'
}
</script>

<style scoped>
.archive {
  width: 100%;
}

.archive-btn {
  width: 100%;
  min-height: 48px;
  padding: 0;
  border: 0;
  background: transparent;
  display: flex;
  align-items: center;
  justify-content: space-between;
  cursor: pointer;
}

.archive-title {
  font-size: 24px;
  line-height: 1.33;
  color: #081B47;
}

.acc-enter-active,
.acc-leave-active {
  transition: height 0.3s ease;
}

.archive-grid {
  display: grid;
  grid-template-columns: auto 110px;
  gap: 16px 8px;
  padding: 12px 0 8px 0;
}

.head-cell {
  font-size: 16px;
  color: #081B47;
}

.row-link {
  font-size: 18px;
  color: #0064FF;
}

.row-link:hover {
  text-decoration: underline;
}

.row-date {
  font-size: 18px;
  color: #081B47;
}

@media (max-width: 1199px) {
  .archive-title {
    font-size: 20px;
  }
}

@media (max-width: 899px) {
  .archive-title {
    font-size: 18px;
  }

  .row-link,
  .row-date {
    font-size: 14px;
  }
}
</style>
