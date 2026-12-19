param(
    [string]$NginxPath = "C:\01-Development\Tools\nginx"
)

$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent
$releaseDir = Join-Path $root "release"

$version = Get-Date -Format "yyyyMMdd-HHmmss"
$packageName = "SocialPlatform-$version"

$packageDir = Join-Path $releaseDir $packageName
$zipFile = Join-Path $releaseDir "$packageName.zip"

Write-Host "============================="
Write-Host "Social Platform Build Package"
Write-Host "============================="

# 檢查Nginx安裝路徑
if (-not (Test-Path "$NginxPath\nginx.exe")) {
    throw "找不到nginx.exe，請確認Nginx路徑"
}

if (-not (Test-Path "$NginxPath\conf\mime.types")) {
    throw "找不到Nginx的mime.types"
}

# 建立安裝包資料夾
New-Item -ItemType Directory -Force -Path $releaseDir | Out-Null

if (Test-Path $packageDir) {
    throw "安裝包資料夾已存在，請稍後重新執行"
}

New-Item -ItemType Directory -Path $packageDir | Out-Null

# 打包Spring Boot
Write-Host "正在打包後端..."

Push-Location "$root\backend"

try {
    & .\gradlew.bat clean bootJar

    if ($LASTEXITCODE -ne 0) {
        throw "後端打包失敗"
    }

    $jar = Get-ChildItem ".\build\libs\*.jar" |
        Where-Object { $_.Name -notlike "*-plain.jar" } |
        Select-Object -First 1

    if (-not $jar) {
        throw "找不到後端JAR檔案"
    }

    Copy-Item $jar.FullName "$packageDir\backend.jar"

} finally {
    Pop-Location
}

# 打包Vue前端
Write-Host "正在打包前端..."

Push-Location "$root\frontend"

try {
    if (-not (Test-Path ".\node_modules")) {
        & npm.cmd ci

        if ($LASTEXITCODE -ne 0) {
            throw "前端套件安裝失敗"
        }
    }

    & npm.cmd run build

    if ($LASTEXITCODE -ne 0) {
        throw "前端打包失敗"
    }

} finally {
    Pop-Location
}

# 複製資料庫SQL
Write-Host "正在複製SQL檔案..."

New-Item -ItemType Directory -Path "$packageDir\DB" | Out-Null

$sqlFiles = Get-ChildItem "$root\DB" -Filter "*.sql" |
    Where-Object {
        $_.Name -eq "01_CreateTables.sql" -or
        $_.Name -match '^\d{2}_USP_.*\.sql$'
    }

if (-not ($sqlFiles | Where-Object { $_.Name -eq "01_CreateTables.sql" })) {
    throw "找不到資料表建立腳本"
}

foreach ($file in $sqlFiles) {
    Copy-Item $file.FullName "$packageDir\DB"
}

# 建立Nginx資料夾
Write-Host "正在建立Nginx環境..."

New-Item -ItemType Directory -Path "$packageDir\nginx" | Out-Null
New-Item -ItemType Directory -Path "$packageDir\nginx\conf" | Out-Null
New-Item -ItemType Directory -Path "$packageDir\nginx\logs" | Out-Null
New-Item -ItemType Directory -Path "$packageDir\nginx\temp" | Out-Null
New-Item -ItemType Directory -Force -Path "$packageDir\nginx\html\social-platform" | Out-Null

# 複製Nginx執行檔及設定
Copy-Item "$NginxPath\nginx.exe" "$packageDir\nginx"
Copy-Item "$NginxPath\conf\mime.types" "$packageDir\nginx\conf"
Copy-Item "$root\deploy\nginx.conf" "$packageDir\nginx\conf"

# 保留Nginx原始授權文件
if (Test-Path "$NginxPath\docs") {
    Copy-Item "$NginxPath\docs" "$packageDir\nginx" -Recurse
}

if (Test-Path "$NginxPath\LICENSE") {
    Copy-Item "$NginxPath\LICENSE" "$packageDir\nginx"
}

if (-not (Test-Path "$packageDir\nginx\docs\LICENSE") -and
    -not (Test-Path "$packageDir\nginx\LICENSE")) {
    throw "找不到Nginx授權文件"
}

# 複製前端正式檔案
Copy-Item "$root\frontend\dist\*" `
    "$packageDir\nginx\html\social-platform" -Recurse

# 保留執行時需要使用的資料夾
Set-Content "$packageDir\nginx\logs\README.txt" "Runtime log files"
Set-Content "$packageDir\nginx\temp\README.txt" "Runtime temporary files"

# 複製安裝腳本
Copy-Item "$root\deploy\install.ps1" "$packageDir"

# 建立安裝說明
$readme = @'
Social Platform 安裝說明

一、環境需求

1. Windows
2. Java 17
3. SQL Server
4. SQL Server 啟用 TCP 1433 及混合驗證模式
5. 首次安裝的 Windows 帳號需具有建立資料庫及登入帳號的權限
6. Port 8000、8080 必須未被占用

二、首次安裝

將 ZIP 解壓縮至可寫入的資料夾。

在安裝包資料夾開啟 PowerShell，執行：

powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install.ps1

依照畫面輸入資料庫連線密碼及系統管理員資訊。

如果 social_app 帳號已存在，請輸入原本的資料庫密碼。
如果系統管理員已存在，安裝程式會保留原本帳號。

三、網站網址

http://127.0.0.1:8000

四、停止系統

在執行安裝程式的 PowerShell 按下 Ctrl+C。

五、日常啟動

首次安裝完成後，執行：

powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install.ps1 -StartOnly

六、日誌位置

後端：logs/backend.log
Nginx：nginx/logs/access.log
Nginx：nginx/logs/error.log

七、注意事項

本安裝包為本機展示環境，不包含Java及SQL Server安裝程式。
本機網站使用HTTP，未提供對外正式環境的HTTPS設定。
'@

Set-Content "$packageDir\README.txt" $readme -Encoding UTF8

# 產生ZIP安裝包
Write-Host "正在產生安裝包..."

Add-Type -AssemblyName System.IO.Compression.FileSystem

[System.IO.Compression.ZipFile]::CreateFromDirectory(
    $packageDir,
    $zipFile,
    [System.IO.Compression.CompressionLevel]::Optimal,
    $true
)

Write-Host "============================="
Write-Host "打包完成"
Write-Host $zipFile
Write-Host "============================="