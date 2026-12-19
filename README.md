# Social Platform 社群平台

## 一、專案介紹

本專案為前後端分離的社群平台，提供會員註冊、登入、貼文管理、留言及系統管理員業務日誌查詢等功能。

後端採用 Spring Boot，前端採用 Vue.js，資料庫使用 SQL Server，並透過 Nginx 提供網站服務及 API 反向代理。

## 二、技術架構

| 類別 | 使用技術 |
| --- | --- |
| 前端 | Vue 3、JavaScript、Vue Router、Vite |
| 後端 | Java 17、Spring Boot、Spring Security、JDBC |
| 資料庫 | Microsoft SQL Server、Stored Procedure |
| Web Server | Nginx |
| 打包工具 | Gradle、npm |
| API 測試 | Postman |
| 版本控管 | Git |

## 三、系統功能

### 一般會員

- 註冊會員及重複帳號檢查
- 會員登入及登出
- 查詢貼文及留言
- 新增、修改及刪除本人貼文
- 新增留言

### 系統管理員

- 首次安裝時初始化管理員帳號
- 查詢社群貼文及留言
- 查詢業務操作日誌
- 管理員專屬頁面及 API 權限驗證

系統管理員不得透過一般會員註冊功能建立。

## 四、系統架構圖

```mermaid
flowchart TD
    A["使用者瀏覽器"]
    B["Nginx Web Server<br/>Port 8000"]
    C["Vue 前端頁面"]
    D["Spring Boot<br/>Port 8080"]
    E["Spring Security"]
    F["Controller"]
    G["Service"]
    H["DAO"]
    I["Stored Procedure"]
    J[("SQL Server<br/>SocialDB<br/>Port 1433")]

    A --> B
    B -->|網站資源| C
    B -->|API 反向代理| D
    D --> E
    E --> F
    F --> G
    G --> H
    H --> I
    I --> J
```

## 五、後端分層設計

| 分層 | 用途 |
| --- | --- |
| Controller | 接收 API 請求及回傳結果 |
| Service | 處理業務邏輯及權限判斷 |
| DAO | 呼叫 Stored Procedure 進行資料存取 |
| Model | 定義資料結構 |
| DTO | 定義 API 傳入及回傳資料 |
| Common | 共用錯誤處理及 API 日誌 |
| Config | 系統安全設定及管理員初始化 |

## 六、資料庫設計

資料庫名稱：SocialDB

### ER Diagram

```mermaid
erDiagram
    USERS ||--o{ POSTS : creates
    USERS ||--o{ COMMENTS : writes
    POSTS ||--o{ COMMENTS : contains

    USERS {
        int UserId PK
        nvarchar UserName
        varchar PhoneNumber UK
        nvarchar Email UK
        varchar PasswordHash
        nvarchar CoverImage
        nvarchar Biography
        varchar Role
    }

    POSTS {
        int PostId PK
        int UserId FK
        nvarchar Content
        nvarchar ImageUrl
        datetime2 createTime
        datetime2 UpdateTime
    }

    COMMENTS {
        int CommentId PK
        int UserId FK
        int PostId FK
        nvarchar Content
        datetime2 createTime
    }

    BUSINESSLOG {
        bigint LogId PK
        int UserId
        varchar Action
        varchar TargetType
        int TargetId
        nvarchar Description
        datetime2 createTime
    }
```

### 資料表說明

| 資料表 | 用途 |
| --- | --- |
| Users | 會員及管理員資料 |
| Posts | 貼文資料 |
| Comments | 貼文留言資料 |
| BusinessLog | 業務操作紀錄 |

BusinessLog 不建立對 Users 或 Posts 的外鍵限制，
以保留系統操作及資料刪除後的原始紀錄。

UserId 為 0 時代表系統操作。

時間欄位使用 DATETIME2(3)，以 UTC 儲存，
API 回傳格式為 yyyy-MM-dd HH:mm:ss.SSS。

## 七、業務日誌

系統會記錄成功的資料異動，包含以下操作：

| Action | 說明 |
| --- | --- |
| REGISTER_USER | 註冊會員 |
| INITIALIZE_ADMIN | 系統管理員初始化 |
| CREATE_POST | 新增貼文 |
| UPDATE_POST | 修改貼文 |
| DELETE_POST | 刪除貼文 |
| CREATE_COMMENT | 新增留言 |

資料異動與業務日誌寫入使用同一個資料庫 Transaction，
若其中一項失敗，則回滾整筆操作。

註冊日誌中的 UserId 為新建立的會員帳號；
API Log 另外記錄實際登入的呼叫者身分。

## 八、API 清單

API Base URL：http://127.0.0.1:8000

| Method | API Path | 功能 |
| --- | --- | --- |
| GET | /api/auth/csrf | 取得 CSRF Token |
| POST | /api/auth/register | 註冊會員 |
| POST | /api/auth/login | 會員登入 |
| GET | /api/auth/me | 查詢登入會員 |
| POST | /api/auth/logout | 會員登出 |
| GET | /api/posts | 查詢貼文 |
| POST | /api/posts | 新增貼文 |
| PUT | /api/posts/{postId} | 修改貼文 |
| DELETE | /api/posts/{postId} | 刪除貼文 |
| GET | /api/posts/{postId}/comments | 查詢留言 |
| POST | /api/posts/{postId}/comments | 新增留言 |
| GET | /api/admin/logs | 查詢業務日誌 |

登入及登出使用 Session 驗證。

POST、PUT、DELETE 等異動請求需提供有效的 CSRF Token。

新增、修改及刪除操作由後端進行會員驗證；
修改及刪除貼文時，另外確認貼文是否屬於操作者本人。

業務日誌僅限 ADMIN 角色查詢。

## 九、安裝方式

### 環境需求

- Windows
- Java 17
- Microsoft SQL Server
- SQL Server 啟用 TCP 1433
- SQL Server 啟用混合驗證模式
- Port 8000、8080 未被占用
- 首次安裝的 Windows 帳號具有必要的 SQL Server 安裝權限

### 首次安裝

1. 將 ZIP 安裝包解壓縮到可寫入的資料夾。
2. 在安裝包資料夾開啟 PowerShell。
3. 執行以下指令：

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install.ps1
```

4. 依照畫面輸入資料庫連線密碼。
5. 輸入首次初始化的系統管理員資訊。
6. 等待系統啟動完成。
7. 開啟 http://127.0.0.1:8000。

若資料庫帳號 social_app 已存在，請輸入既有的密碼。

若系統管理員已存在，安裝程式會保留原有帳號及密碼。

### 日常啟動

完成首次安裝後，可使用以下指令啟動：

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install.ps1 -StartOnly
```

### 停止系統

在執行安裝程式的 PowerShell 視窗按下 Ctrl+C。

## 十、原始碼打包

原始碼打包需要 Java 17、Node.js、npm 及 Nginx。

在專案根目錄執行：

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\deploy\build-package.ps1
```

可透過 NginxPath 參數指定 Nginx 安裝位置：

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\deploy\build-package.ps1 -NginxPath "C:\Tools\nginx"
```

打包完成後，安裝包會產生於 release 資料夾。

## 十一、資安設計

- 使用 JDBC 參數化查詢，降低 SQL Injection 風險。
- Stored Procedure 使用固定 SQL 及傳入參數。
- 應用程式資料庫帳號授予所需的 SP 執行權限。
- 使用 Vue 文字插值顯示使用者內容，避免直接執行 HTML。
- Nginx 設定 Content Security Policy 等安全標頭。
- 使用 Spring Security CSRF Token 防護。
- 密碼使用 BCrypt 雜湊後儲存。
- 使用 Spring Security Session 及角色權限驗證。
- 資料庫及管理員密碼不寫死於程式碼。

目前已進行本機基本功能及資安案例測試，
未進行完整的第三方滲透測試或弱點掃描。

## 十二、日誌管理

| 日誌 | 儲存位置 |
| --- | --- |
| 後端系統及 API Log | logs/backend.log |
| Nginx Access Log | nginx/logs/access.log |
| Nginx Error Log | nginx/logs/error.log |
| 業務日誌 | dbo.BusinessLog |

開發者可透過環境變數調整 Log 等級：

| 環境變數 | 預設等級 |
| --- | --- |
| LOG_LEVEL | INFO |
| APP_LOG_LEVEL | INFO |
| SECURITY_LOG_LEVEL | INFO |
| API_LOG_LEVEL | INFO |

可依照開發與維運需求設定為 DEBUG、INFO、WARN 或 ERROR。

## 十三、專案目錄

```text
social-platform/
├── DB/
├── backend/
├── frontend/
├── deploy/
│   ├── nginx.conf
│   ├── install.ps1
│   └── build-package.ps1
├── .gitignore
└── README.md
```

## 十四、使用限制

本專案目前為 Windows 本機展示及測試環境。

安裝包不包含 Java 或 SQL Server 本體安裝程式。

網站僅提供本機 HTTP 連線。
如需對外正式部署，應另外配置 HTTPS、有效的資料庫伺服器憑證、
登入嘗試限制及正式環境的安全性設定。