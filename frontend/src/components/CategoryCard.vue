<template>
  <div class="card">
    <div class="card-head">
      <svg xmlns="http://www.w3.org/2000/svg" width="36" height="36" viewBox="0 0 24 24" fill="#081B47" class="card-icon">
        <path :d="icons[card.icon]" />
      </svg>
      <h2 class="card-title">{{ card.title }}</h2>
    </div>

    <div class="card-links">
      <router-link
        v-for="link in card.links"
        :key="link.label"
        :to="link.to"
        class="card-link"
      >
        {{ link.label }}
      </router-link>
    </div>
  </div>
</template>

<script setup>
import { icons } from '@/data/servicesData'

defineProps({
  card: Object
})
</script>

<style scoped>
.card {
  display: flex;
  flex-direction: column;
  gap: 24px;
  max-width: 312px;
  width: 100%;
  padding: 16px 16px 32px 16px;
  background: #F4F6FB;
}

.card-head {
  display: flex;
  align-items: flex-start;
  gap: 16px;
}

.card-icon {
  flex-shrink: 0;
}

.card-title {
  margin: 0;
  font-weight: 400;
  font-size: 32px;
  line-height: 1;
  color: #081B47;
}

.card-links {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.card-link {
  font-size: 18px;
  line-height: 1.44;
  color: #081B47;
  transition: color 0.15s;
}

.card-link:hover {
  color: #0064FF;
}

@media (max-width: 1199px) {
  .card-title {
    font-size: 24px;
    line-height: 1.4;
  }
}

@media (max-width: 899px) {
  .card-link {
    font-size: 14px;
    line-height: 1.57;
  }
}

@media (max-width: 599px) {
  .card {
    max-width: unset;
  }
}
</style>
