<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { auth } from '@/auth'
import { postApi, commentApi } from '@/api'

const posts = ref([])
const loading = ref(false)
const saving = ref(false)
const error = ref('')

const newPost = reactive({
  content: '',
  imageUrl: '',
})

const editingPostId = ref(null)

const editPost = reactive({
  content: '',
  imageUrl: '',
})

const comments = reactive({})
const commentContents = reactive({})
const openedComments = reactive({})
const commentErrors = reactive({})

// 一般會員可操作貼文及留言
const canWrite = computed(() => auth.user?.role === 'USER')

// 確認是否為本人貼文
function isOwner(post) {
  return canWrite.value && auth.user?.userId === post.userId
}

// 查詢所有貼文
async function loadPosts() {
  loading.value = true
  error.value = ''

  try {
    posts.value = await postApi.getPosts()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

// 新增貼文
async function createPost() {
  error.value = ''

  if (!newPost.content.trim()) {
    error.value = '請輸入貼文內容'
    return
  }

  saving.value = true

  try {
    await postApi.create({
      content: newPost.content.trim(),
      imageUrl: newPost.imageUrl.trim() || null,
    })

    newPost.content = ''
    newPost.imageUrl = ''

    await loadPosts()
  } catch (e) {
    error.value = e.message
  } finally {
    saving.value = false
  }
}

// 帶入原本的貼文資料
function startEdit(post) {
  editingPostId.value = post.postId
  editPost.content = post.content
  editPost.imageUrl = post.imageUrl || ''
}

// 取消修改貼文
function cancelEdit() {
  editingPostId.value = null
  editPost.content = ''
  editPost.imageUrl = ''
}

// 修改貼文
async function updatePost(postId) {
  error.value = ''

  if (!editPost.content.trim()) {
    error.value = '請輸入貼文內容'
    return
  }

  saving.value = true

  try {
    await postApi.update(postId, {
      content: editPost.content.trim(),
      imageUrl: editPost.imageUrl.trim() || null,
    })

    cancelEdit()
    await loadPosts()
  } catch (e) {
    error.value = e.message
  } finally {
    saving.value = false
  }
}

// 刪除貼文
async function deletePost(postId) {
  if (!window.confirm('確定要刪除這篇貼文嗎？')) {
    return
  }

  error.value = ''
  saving.value = true

  try {
    await postApi.delete(postId)

    delete comments[postId]
    delete openedComments[postId]
    delete commentContents[postId]

    if (editingPostId.value === postId) {
      cancelEdit()
    }

    await loadPosts()
  } catch (e) {
    error.value = e.message
  } finally {
    saving.value = false
  }
}

// 查詢貼文留言
async function loadComments(postId) {
  commentErrors[postId] = ''

  try {
    comments[postId] = await commentApi.getComments(postId)
  } catch (e) {
    commentErrors[postId] = e.message
  }
}

// 展開或收合留言
async function toggleComments(postId) {
  openedComments[postId] = !openedComments[postId]

  if (openedComments[postId]) {
    await loadComments(postId)
  }
}

// 新增留言
async function createComment(postId) {
  commentErrors[postId] = ''

  const content = (commentContents[postId] || '').trim()

  if (!content) {
    commentErrors[postId] = '請輸入留言內容'
    return
  }

  saving.value = true

  try {
    await commentApi.create(postId, { content })
    commentContents[postId] = ''
    await loadComments(postId)
  } catch (e) {
    commentErrors[postId] = e.message
  } finally {
    saving.value = false
  }
}

onMounted(loadPosts)
</script>

<template>
  <section class="feed">
    <h1>社群動態</h1>

    <p v-if="error" class="error-message" role="alert">{{ error }}</p>

    <!-- 新增貼文 -->
    <form v-if="canWrite" class="post-card" @submit.prevent="createPost">
      <h2>新增貼文</h2>

      <textarea
        v-model="newPost.content"
        placeholder="分享你的想法..."
        rows="4"
        maxlength="2000"
        aria-label="貼文內容"
        required
      />

      <label for="imageUrl">圖片網址（選填）</label>
      <input
        id="imageUrl"
        v-model="newPost.imageUrl"
        type="url"
        placeholder="https://..."
        maxlength="500"
      />

      <div class="post-actions">
        <button class="primary-button" :disabled="saving">
          發布貼文
        </button>
      </div>
    </form>

    <div v-else-if="auth.ready && !auth.user" class="post-card">
      <RouterLink to="/login">登入會員</RouterLink>
      後即可發表貼文及留言。
    </div>

    <p v-if="loading">載入中...</p>

    <p v-else-if="posts.length === 0 && !error" class="muted">
      目前沒有貼文。
    </p>

    <!-- 貼文列表 -->
    <article v-for="post in posts" :key="post.postId" class="post-card">
      <div class="post-author">{{ post.userName }}</div>

      <div class="post-time">
        發布於 {{ post.createTime }} UTC
      </div>

      <div v-if="post.UpdateTime" class="post-time">
        最後修改於 {{ post.UpdateTime }} UTC
      </div>

      <!-- 修改貼文 -->
      <form
        v-if="editingPostId === post.postId && isOwner(post)"
        @submit.prevent="updatePost(post.postId)"
      >
        <textarea
          v-model="editPost.content"
          rows="4"
          maxlength="2000"
          aria-label="修改貼文內容"
          required
        />

        <label :for="`edit-image-${post.postId}`">圖片網址（選填）</label>
        <input
          :id="`edit-image-${post.postId}`"
          v-model="editPost.imageUrl"
          type="url"
          maxlength="500"
        />

        <div class="post-actions">
          <button class="primary-button" :disabled="saving">
            儲存
          </button>

          <button type="button" class="secondary-button" @click="cancelEdit">
            取消
          </button>
        </div>
      </form>

      <template v-else>
        <p class="post-content">{{ post.content }}</p>

        <img
          v-if="post.imageUrl"
          :src="post.imageUrl"
          class="post-image"
          alt="貼文圖片"
          loading="lazy"
          referrerpolicy="no-referrer"
        />

        <div v-if="isOwner(post)" class="post-actions">
          <button class="secondary-button" :disabled="saving" @click="startEdit(post)">
            修改
          </button>

          <button class="danger-button" :disabled="saving" @click="deletePost(post.postId)">
            刪除
          </button>
        </div>
      </template>

      <!-- 留言區 -->
      <div class="comment-section">
        <button class="secondary-button" @click="toggleComments(post.postId)">
          {{ openedComments[post.postId] ? '收合留言' : '查看留言' }}
        </button>

        <div v-if="openedComments[post.postId]" class="comment-list">
          <p
            v-if="commentErrors[post.postId]"
            class="error-message"
            role="alert"
          >
            {{ commentErrors[post.postId] }}
          </p>

          <p v-else-if="!comments[post.postId]" class="muted">
            載入留言中...
          </p>

          <p v-else-if="comments[post.postId].length === 0" class="muted">
            目前沒有留言。
          </p>

          <div
            v-for="comment in comments[post.postId]"
            :key="comment.commentId"
            class="comment-item"
          >
            <strong>{{ comment.userName }}</strong>
            <div class="post-time">{{ comment.createTime }} UTC</div>
            <p class="post-content">{{ comment.content }}</p>
          </div>

          <form
            v-if="canWrite"
            class="comment-form"
            @submit.prevent="createComment(post.postId)"
          >
            <input
              v-model="commentContents[post.postId]"
              placeholder="輸入留言..."
              aria-label="留言內容"
              maxlength="1000"
              required
            />

            <button class="primary-button" :disabled="saving">
              送出
            </button>
          </form>
        </div>
      </div>
    </article>
  </section>
</template>

<style scoped>
h2 {
  font-size: 18px;
  margin: 0 0 16px;
}

textarea {
  resize: vertical;
  margin-top: 12px;
}

.post-actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
  margin-top: 16px;
}

.danger-button {
  border: 1px solid #e5b7b7;
  background: white;
  color: #b02a37;
}

.danger-button:hover:not(:disabled) {
  background: #fce9e8;
}

.comment-section {
  border-top: 1px solid #e2e8e5;
  margin-top: 18px;
  padding-top: 16px;
}

.comment-list {
  margin-top: 16px;
}

.comment-item {
  background: #f2f5f4;
  border-radius: 8px;
  padding: 14px;
  margin-bottom: 10px;
}

.comment-item p {
  margin-bottom: 0;
}

.comment-form {
  display: flex;
  gap: 8px;
  margin-top: 15px;
}

.comment-form input {
  flex: 1;
  min-width: 0;
}

.comment-form button {
  flex-shrink: 0;
}
</style>