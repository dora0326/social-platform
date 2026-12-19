<script setup>
import { ref, onMounted } from 'vue'
import { adminApi } from '@/api'

const logs = ref([])
const loading = ref(false)
const error = ref('')

// 查詢業務日誌
async function loadLogs() {
  loading.value = true
  error.value = ''

  try {
    logs.value = await adminApi.getBusinessLogs()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

onMounted(loadLogs)
</script>

<template>
  <section>
    <div class="page-header">
      <div>
        <h1>業務日誌</h1>
        <p class="muted">查詢會員及系統操作紀錄。</p>
      </div>

      <button class="primary-button" :disabled="loading" @click="loadLogs">
        重新查詢
      </button>
    </div>

    <p v-if="error" class="error-message" role="alert">{{ error }}</p>
    <p v-else-if="loading">載入中...</p>

    <div v-else class="table-container">
      <table>
        <thead>
          <tr>
            <th>日誌ID</th>
            <th>操作者ID</th>
            <th>操作者名稱</th>
            <th>操作項目</th>
            <th>對象類型</th>
            <th>對象ID</th>
            <th>操作說明</th>
            <th>操作時間（UTC）</th>
          </tr>
        </thead>

        <tbody>
          <tr v-for="log in logs" :key="log.logId">
            <td>{{ log.logId }}</td>
            <td>{{ log.userId }}</td>
            <td>{{ log.userName || '系統' }}</td>
            <td>{{ log.action }}</td>
            <td>{{ log.targetType }}</td>
            <td>{{ log.targetId }}</td>
            <td>{{ log.description }}</td>
            <td>{{ log.createTime }}</td>
          </tr>

          <tr v-if="logs.length === 0">
            <td colspan="8" class="empty-message">目前沒有操作紀錄。</td>
          </tr>
        </tbody>
      </table>
    </div>
  </section>
</template>

<style scoped>
.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 22px;
}

.page-header h1 {
  margin-bottom: 8px;
}

.page-header p {
  margin: 0;
}

.table-container {
  overflow-x: auto;
  background: white;
  border: 1px solid #dce5e1;
  border-radius: 10px;
}

table {
  width: 100%;
  border-collapse: collapse;
  font-size: 14px;
}

th,
td {
  text-align: left;
  padding: 14px 12px;
  border-bottom: 1px solid #e3eae6;
  white-space: nowrap;
}

th {
  background: #e6efea;
  color: #214c40;
}

tbody tr:hover {
  background: #f4f8f6;
}

.empty-message {
  text-align: center;
  padding: 30px;
}
</style>