/**
 * 呼叫後端API
 *
 * @param path API路徑
 * @param options 請求設定
 * @returns API回傳結果
 */
async function request(path, options = {}) {
  const { method = 'GET', data, form = false } = options
  const headers = new Headers()

  headers.set('Accept', 'application/json')

  // 新增、修改、刪除前先取得CSRF Token
  if (['POST', 'PUT', 'PATCH', 'DELETE'].includes(method)) {
    const csrf = await request('/api/auth/csrf')
    headers.set(csrf.headerName, csrf.token)
  }

  const config = {
    method,
    headers,
    credentials: 'same-origin',
    cache: 'no-store',
  }

  // 依API需求設定傳入格式
  if (data !== undefined) {
    if (form) {
      headers.set('Content-Type', 'application/x-www-form-urlencoded')
      config.body = new URLSearchParams(data)
    } else {
      headers.set('Content-Type', 'application/json')
      config.body = JSON.stringify(data)
    }
  }

  const response = await fetch(path, config)
  const text = await response.text()

  let result = null

  if (text) {
    try {
      result = JSON.parse(text)
    } catch {
      result = text
    }
  }

  // 處理後端回傳的錯誤訊息
  if (!response.ok) {
    const error = new Error(result?.message || `操作失敗（${response.status}）`)
    error.status = response.status
    throw error
  }

  return result
}

// 會員API
export const authApi = {

  // 註冊會員
  register(data) {
    return request('/api/auth/register', { method: 'POST', data })
  },

  // 會員登入
  login(phoneNumber, password) {
    return request('/api/auth/login', {
      method: 'POST',
      data: { phoneNumber, password },
      form: true,
    })
  },

  // 查詢登入會員
  getCurrentUser() {
    return request('/api/auth/me')
  },

  // 會員登出
  logout() {
    return request('/api/auth/logout', { method: 'POST' })
  },
}

// 貼文API
export const postApi = {

  // 查詢貼文
  getPosts() {
    return request('/api/posts')
  },

  // 新增貼文
  create(data) {
    return request('/api/posts', { method: 'POST', data })
  },

  // 修改貼文
  update(postId, data) {
    return request(`/api/posts/${postId}`, { method: 'PUT', data })
  },

  // 刪除貼文
  delete(postId) {
    return request(`/api/posts/${postId}`, { method: 'DELETE' })
  },
}

// 留言API
export const commentApi = {

  // 查詢貼文留言
  getComments(postId) {
    return request(`/api/posts/${postId}/comments`)
  },

  // 新增留言
  create(postId, data) {
    return request(`/api/posts/${postId}/comments`, { method: 'POST', data })
  },
}

// 系統管理員API
export const adminApi = {

  // 查詢業務日誌
  getBusinessLogs() {
    return request('/api/admin/logs')
  },
}