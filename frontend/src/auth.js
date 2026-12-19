import { reactive } from 'vue'
import { authApi } from '@/api'

// 會員登入狀態
export const auth = reactive({
  user: null,
  ready: false,
})

// 取得目前登入的會員
export async function loadCurrentUser() {
  try {
    auth.user = await authApi.getCurrentUser()
  } catch (error) {
    auth.user = null

    if (error.status !== 401) {
      throw error
    }
  } finally {
    auth.ready = true
  }

  return auth.user
}

// 會員登入
export async function login(phoneNumber, password) {
  await authApi.login(phoneNumber, password)
  await loadCurrentUser()

  if (!auth.user) {
    throw new Error('無法取得登入會員資料')
  }
}

// 會員登出
export async function logout() {
  await authApi.logout()
  auth.user = null
}