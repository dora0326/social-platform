<script setup>
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { authApi } from '@/api'

const router = useRouter()

const form = reactive({
  userName: '',
  phoneNumber: '',
  email: '',
  password: '',
})

const confirmPassword = ref('')
const error = ref('')
const loading = ref(false)

// 註冊會員
async function submitRegister() {
  error.value = ''

  if (form.password !== confirmPassword.value) {
    error.value = '兩次輸入的密碼不一致'
    return
  }

  loading.value = true

  try {
    await authApi.register({ ...form })
    await router.push({
      path: '/login',
      query: { registered: '1' },
    })
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <section class="auth-panel">
    <h1>註冊會員</h1>

    <form @submit.prevent="submitRegister">
      <label for="userName">會員名稱</label>
      <input
        id="userName"
        v-model.trim="form.userName"
        placeholder="請輸入會員名稱"
        maxlength="50"
        autocomplete="name"
        required
      />

      <label for="registerPhone">手機號碼</label>
      <input
        id="registerPhone"
        v-model.trim="form.phoneNumber"
        type="tel"
        placeholder="09xxxxxxxx"
        pattern="09[0-9]{8}"
        maxlength="10"
        autocomplete="tel"
        required
      />

      <label for="email">電子郵件</label>
      <input
        id="email"
        v-model.trim="form.email"
        type="email"
        placeholder="example@email.com"
        maxlength="255"
        autocomplete="email"
        required
      />

      <label for="registerPassword">密碼</label>
      <input
        id="registerPassword"
        v-model="form.password"
        type="password"
        placeholder="至少8個字元"
        minlength="8"
        maxlength="72"
        autocomplete="new-password"
        required
      />

      <label for="confirmPassword">確認密碼</label>
      <input
        id="confirmPassword"
        v-model="confirmPassword"
        type="password"
        placeholder="請再次輸入密碼"
        autocomplete="new-password"
        required
      />

      <p v-if="error" class="error-message" role="alert">{{ error }}</p>

      <button class="primary-button full-width" :disabled="loading">
        {{ loading ? '註冊中...' : '註冊' }}
      </button>
    </form>

    <p class="auth-footer">
      已經有帳號？
      <RouterLink to="/login">會員登入</RouterLink>
    </p>
  </section>
</template>