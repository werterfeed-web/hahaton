<template>
  <div class="stub">
    <nav class="crumbs">
      <router-link to="/services" class="crumb-link">ВСЕ СЕРВИСЫ</router-link>
      <span class="crumb-sep">/</span>
      <span class="crumb-now">{{ title.toUpperCase() }}</span>
    </nav>

    <h1 class="stub-title">{{ title }}</h1>

    <hr class="line" />

    <div class="stub-box">
      <span class="tag">Заглушка</span>
      <p class="stub-text">
        Раздел <code>{{ route.fullPath }}</code> отключён в демо-копии.
        Открыта только страница «Все сервисы».
      </p>
      <router-link to="/services" class="back-btn">
        Вернуться во «Все сервисы»
      </router-link>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRoute } from 'vue-router'

const route = useRoute()
const title = computed(() => route.meta.title || 'Раздел-заглушка')
</script>

<style scoped>
.stub {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.crumbs {
  display: flex;
  align-items: center;
  gap: 8px;
}

.crumb-link {
  font-size: 12px;
  color: #0064FF;
  text-decoration: underline;
}

.crumb-sep {
  font-size: 14px;
}

.crumb-now {
  font-size: 12px;
}

.stub-title {
  margin: 0;
  font-weight: 400;
  font-size: 48px;
  line-height: 1;
}

.stub-box {
  background: #F4F6FB;
  padding: 32px 24px;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 16px;
  max-width: 680px;
}

.tag {
  padding: 4px 10px;
  font-size: 12px;
  font-weight: 500;
  text-transform: uppercase;
  color: #0064FF;
  background: rgba(0, 100, 255, 0.16);
  border-radius: 4px;
}

.stub-text {
  margin: 0;
  font-size: 18px;
  line-height: 1.44;
}

.back-btn {
  padding: 10px 16px;
  font-size: 18px;
  color: #FFFFFF;
  background: #0064FF;
  border-radius: 4px;
}

.back-btn:hover {
  opacity: 0.9;
}
</style>
