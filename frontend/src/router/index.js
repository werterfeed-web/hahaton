import { createRouter, createWebHistory } from 'vue-router'
import ServicesView from '@/views/ServicesView.vue'
import AttendanceView from '@/views/AttendanceView.vue'
import StubView from '@/views/StubView.vue'

const routes = [
  { path: '/', redirect: '/services' },
  { path: '/services', component: ServicesView, meta: { title: 'Все сервисы' } },
  { path: '/attendance', component: AttendanceView, meta: { title: 'Посещаемость' } },
  { path: '/courses', component: StubView, meta: { title: 'Обучение' } },
  { path: '/schedules', component: StubView, meta: { title: 'Расписание' } },
  { path: '/projects', component: StubView, meta: { title: 'Проекты' } },
  { path: '/services/payment', component: StubView, meta: { title: 'Финансы' } },
  { path: '/profile', component: StubView, meta: { title: 'Профиль пользователя' } },
  { path: '/services/support', component: StubView, meta: { title: 'Служба поддержки' } },
  { path: '/:pathMatch(.*)*', component: StubView, meta: { title: 'Раздел в разработке' } }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.afterEach((to) => {
  document.title = to.meta.title ? to.meta.title + ' | Личный кабинет ТГУ' : 'Все сервисы'
})

export default router
