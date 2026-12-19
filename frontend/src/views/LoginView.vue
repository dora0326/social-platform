<script setup>
import { ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { login } from '@/auth'

const router = useRouter()
const route = useRoute()

const phoneNumber = ref('')
const password = ref('')
const error = ref('')
const loading = ref(false)

// 會員登入
async function submitLogin() {
  error.value = ''
  loading.value = true

  try {
    await login(phoneNumber.value, password.value)
    await router.push('/')
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <section class="auth-panel">
    <h1>會員登入</h1>
    <p class="muted">登入後即可發表貼文及留言。</p>

    <p v-if="route.query.registered === '1'" class="success-message">
      註冊成功，請登入。
    </p>

    <form @submit.prevent="submitLogin">
      <label for="phoneNumber">手機號碼</label>
      <input
        id="phoneNumber"
        v-model.trim="phoneNumber"
        type="tel"
        placeholder="09xxxxxxxx"
        pattern="09[0-9]{8}"
        maxlength="10"
        autocomplete="username"
        required
      />

      <label for="password">密碼</label>
      <input
        id="password"
        v-model="password"
        type="password"
        placeholder="請輸入密碼"
        autocomplete="current-password"
        required
      />

      <p v-if="error" class="error-message" role="alert">{{ error }}</p>

      <button class="primary-button full-width" :disabled="loading">
        {{ loading ? '登入中...' : '登入' }}
      </button>
    </form>

    <p class="auth-footer">
      還沒有帳號？
      <RouterLink to="/register">註冊會員</RouterLink>
    </p>
  </section>
</template>