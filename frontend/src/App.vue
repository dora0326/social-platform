<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { auth, loadCurrentUser, logout } from '@/auth'

const router = useRouter()
const error = ref('')
const loading = ref(false)

// 查詢登入狀態
onMounted(async () => {
  try {
    await loadCurrentUser()
  } catch (e) {
    error.value = e.message
  }
})

// 登出會員
async function handleLogout() {
  loading.value = true
  error.value = ''

  try {
    await logout()
    await router.push('/login')
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <header class="navbar">
    <div class="nav-container">
      <RouterLink to="/" class="brand">Social Platform</RouterLink>

      <nav v-if="auth.ready" class="nav-links">
        <RouterLink to="/">首頁</RouterLink>

        <!-- 已登入會員 -->
        <template v-if="auth.user">

          <!-- 系統管理員專屬選單 -->
          <RouterLink v-if="auth.user.role === 'ADMIN'" to="/admin/logs">
            業務日誌
          </RouterLink>

          <span class="member-name">{{ auth.user.userName }}</span>

          <button
            class="secondary-button"
            :disabled="loading"
            @click="handleLogout"
          >
            登出
          </button>
        </template>

        <!-- 尚未登入會員 -->
        <template v-else>
          <RouterLink to="/login">登入</RouterLink>
          <RouterLink to="/register">註冊</RouterLink>
        </template>
      </nav>
    </div>
  </header>

  <main class="main-container">
    <p v-if="error" class="error-message" role="alert">{{ error }}</p>
    <RouterView />
  </main>
</template>

<style>
* {
  box-sizing: border-box;
}

body {
  margin: 0;
  background: #f2f5f4;
  color: #23332f;
  font-family: "Microsoft JhengHei", Arial, sans-serif;
  font-size: 15px;
}

a {
  color: #286b58;
  text-decoration: none;
}

a:hover {
  text-decoration: underline;
}

h1 {
  font-size: 26px;
  margin: 0 0 20px;
}

/* 導覽列 */
.navbar {
  background: #ffffff;
  border-bottom: 1px solid #dce5e1;
}

.nav-container {
  max-width: 1100px;
  min-height: 68px;
  margin: auto;
  padding: 12px 24px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 16px;
  flex-wrap: wrap;
}

.brand {
  font-size: 21px;
  font-weight: bold;
  color: #214c40;
}

.nav-links {
  display: flex;
  align-items: center;
  gap: 18px;
  flex-wrap: wrap;
}

.member-name {
  font-weight: bold;
}

/* 主要內容區 */
.main-container {
  max-width: 1100px;
  margin: 32px auto;
  padding: 0 20px;
}

/* 登入及註冊區 */
.auth-panel {
  max-width: 420px;
  margin: 40px auto;
  padding: 32px;
  background: white;
  border: 1px solid #dce5e1;
  border-radius: 14px;
}

/* 表單欄位 */
label {
  display: block;
  font-weight: bold;
  margin: 18px 0 8px;
}

input,
textarea {
  width: 100%;
  padding: 12px;
  border: 1px solid #cbd7d1;
  border-radius: 7px;
  font: inherit;
  color: inherit;
}

input:focus,
textarea:focus {
  outline: 2px solid #77ad99;
  outline-offset: 1px;
}

/* 按鈕 */
button {
  font: inherit;
  cursor: pointer;
  border-radius: 7px;
  padding: 10px 16px;
}

button:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.primary-button {
  background: #286b58;
  border: 1px solid #286b58;
  color: white;
}

.primary-button:hover:not(:disabled) {
  background: #205647;
}

.secondary-button {
  background: white;
  border: 1px solid #cbd7d1;
  color: #286b58;
}

.full-width {
  width: 100%;
  margin-top: 22px;
}

.auth-footer {
  text-align: center;
  margin-top: 24px;
}

/* 文字及提示訊息 */
.muted,
.post-time {
  color: #718079;
}

.error-message {
  background: #fce9e8;
  color: #a12626;
  padding: 12px;
  border-radius: 7px;
}

.success-message {
  background: #e2f3e9;
  color: #24623e;
  padding: 12px;
  border-radius: 7px;
}

/* 貼文列表 */
.feed {
  max-width: 700px;
  margin: auto;
}

.post-card {
  background: white;
  border: 1px solid #dce5e1;
  border-radius: 12px;
  padding: 22px;
  margin-bottom: 16px;
}

.post-author {
  font-weight: bold;
  font-size: 17px;
}

.post-time {
  font-size: 12px;
  margin-top: 4px;
}

.post-content {
  line-height: 1.8;
  white-space: pre-wrap;
  overflow-wrap: anywhere;
}

.post-image {
  width: 100%;
  max-height: 450px;
  object-fit: contain;
  border-radius: 8px;
}

/* 手機版畫面調整 */
@media (max-width: 600px) {
  .auth-panel {
    padding: 24px;
    margin: 20px auto;
  }

  .nav-container {
    padding: 12px 20px;
  }

  .nav-links {
    gap: 12px;
  }
}
</style>