import { createRouter, createWebHistory } from 'vue-router'
import { auth, loadCurrentUser } from '@/auth'

import HomeView from '@/views/HomeView.vue'
import LoginView from '@/views/LoginView.vue'
import RegisterView from '@/views/RegisterView.vue'
import BusinessLogView from '@/views/BusinessLogView.vue'

// 頁面路由設定
const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),

  routes: [
    {
      path: '/',
      name: 'home',
      component: HomeView,
    },
    {
      path: '/login',
      name: 'login',
      component: LoginView,
    },
    {
      path: '/register',
      name: 'register',
      component: RegisterView,
    },
    {
      path: '/admin/logs',
      name: 'businessLogs',
      component: BusinessLogView,
      meta: { adminOnly: true },
    },
    {
      path: '/:pathMatch(.*)*',
      redirect: '/',
    },
  ],
})

// 管理員頁面權限檢查
router.beforeEach(async (to) => {
  if (!to.meta.adminOnly) {
    return true
  }

  try {
    await loadCurrentUser()
  } catch {
    return { name: 'home' }
  }

  if (!auth.user) {
    return { name: 'login' }
  }

  if (auth.user.role !== 'ADMIN') {
    return { name: 'home' }
  }

  return true
})

export default router