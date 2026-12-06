<template>
  <div class="services">
    <nav class="crumbs">
      <router-link to="/stub/home" class="crumb-link">ГЛАВНАЯ</router-link>
      <span class="crumb-sep">/</span>
      <span class="crumb-now">ВСЕ СЕРВИСЫ</span>
    </nav>

    <h1 class="main-title">Все сервисы</h1>

    <main class="content">
      <hr class="line" />

      <div class="cols">
        <div v-for="(col, i) in data.columns" :key="i" class="col">
          <CategoryCard v-for="card in col" :key="card.id" :card="card" />
        </div>
      </div>

      <hr class="line" />

      <ArchiveAccordion :list="data.archive" />
    </main>
  </div>
</template>

<script setup>
import CategoryCard from '@/components/CategoryCard.vue'
import ArchiveAccordion from '@/components/ArchiveAccordion.vue'

defineProps({
  data: Object
})
</script>

<style scoped>
.services {
  display: flex;
  flex-direction: column;
  gap: 16px;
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

.main-title {
  margin: 0;
  font-weight: 400;
  font-size: 48px;
  line-height: 0.8;
  color: #081B47;
  padding: 4px 0;
}

.content {
  display: flex;
  flex-direction: column;
  gap: 24px;
  padding-top: 8px;
}

.cols {
  display: flex;
  flex-wrap: wrap;
  gap: 24px;
  align-items: flex-start;
}

.col {
  display: flex;
  flex-direction: column;
  gap: 24px;
  max-width: 320px;
  width: 100%;
}

@media (max-width: 1199px) {
  .main-title {
    font-size: 40px;
    line-height: 1.1;
  }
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

  .col {
    max-width: unset;
  }
}
</style>
