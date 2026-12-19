param(
    [switch]$StartOnly
)

$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$nginxDir = Join-Path $root "nginx"
$nginxExe = Join-Path $nginxDir "nginx.exe"
$jarFile = Join-Path $root "backend.jar"
$dbDir = Join-Path $root "DB"

$nginxStarted = $false

# 取得密碼，不顯示輸入內容
function Read-Password($message) {
    return [System.Net.NetworkCredential]::new(
        "",
        (Read-Host $message -AsSecureString)
    ).Password
}

# 建立資料庫連線
function Open-Database($database, [switch]$UseAppLogin) {

    $builder = New-Object System.Data.SqlClient.SqlConnectionStringBuilder

    $builder["Data Source"] = "tcp:localhost,1433"
    $builder["Initial Catalog"] = $database
    $builder["Encrypt"] = $true
    $builder["TrustServerCertificate"] = $true
    $builder["Connect Timeout"] = 10

    if ($UseAppLogin) {
        $builder["Integrated Security"] = $false
        $builder["User ID"] = "social_app"
        $builder["Password"] = $dbPassword
    } else {
        $builder["Integrated Security"] = $true
    }

    $connection = New-Object System.Data.SqlClient.SqlConnection
    $connection.ConnectionString = $builder.get_ConnectionString()
    $connection.Open()

    return $connection
}

# 執行SQL語法
function Invoke-DatabaseSql {
    param(
        $Connection,
        [string]$Sql,
        [string]$Password,
        [switch]$Scalar
    )

    $command = $Connection.CreateCommand()
    $command.CommandText = $Sql
    $command.CommandTimeout = 120

    try {
        if ($PSBoundParameters.ContainsKey("Password")) {
            $parameter = $command.Parameters.Add(
                "@Password",
                [System.Data.SqlDbType]::NVarChar,
                128
            )

            $parameter.Value = $Password
        }

        if ($Scalar) {
            return $command.ExecuteScalar()
        }

        $null = $command.ExecuteNonQuery()

    } finally {
        $command.Dispose()
    }
}

Push-Location $root

try {
    Write-Host "============================="
    Write-Host "Social Platform"
    Write-Host "============================="

    # 檢查執行環境
    if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
        throw "找不到Java，請先安裝Java 17"
    }

    if (-not (Test-Path $jarFile)) {
        throw "找不到backend.jar"
    }

    if (-not (Test-Path $nginxExe)) {
        throw "找不到nginx.exe"
    }

    # 確認連接埠未被占用
    foreach ($port in @(8000, 8080)) {
        if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
            throw "Port $port 已被占用，請先停止原本的服務"
        }
    }

    # 輸入資料庫密碼
    $dbPassword = Read-Password "請輸入資料庫連線密碼"

    if ($dbPassword.Length -lt 8 -or $dbPassword.Length -gt 128) {
        throw "資料庫密碼長度需為8至128個字元"
    }

    # 首次安裝時建立資料庫
    if (-not $StartOnly) {

        Write-Host "開始建立資料庫..."

        if (-not (Test-Path $dbDir)) {
            throw "找不到DB資料夾"
        }

        $master = Open-Database "master"

        try {
            # 檢查SQL Server驗證模式
            $windowsOnly = Invoke-DatabaseSql `
                -Connection $master `
                -Sql "SELECT SERVERPROPERTY('IsIntegratedSecurityOnly')" `
                -Scalar

            if ($windowsOnly -eq 1) {
                throw "SQL Server尚未啟用混合驗證模式"
            }

            # 建立資料庫，使用獨立的實體檔案名稱
            Invoke-DatabaseSql -Connection $master -Sql @'
IF DB_ID(N'SocialDB') IS NULL
BEGIN
    DECLARE @dataPath NVARCHAR(4000);
    DECLARE @logPath NVARCHAR(4000);
    DECLARE @fileId VARCHAR(32);
    DECLARE @dataFile NVARCHAR(4000);
    DECLARE @logFile NVARCHAR(4000);
    DECLARE @sql NVARCHAR(MAX);
    DECLARE @quote NCHAR(1) = NCHAR(39);

    -- 取得SQL Server預設檔案路徑
    SET @dataPath = CONVERT(NVARCHAR(4000), SERVERPROPERTY('InstanceDefaultDataPath'));
    SET @logPath = CONVERT(NVARCHAR(4000), SERVERPROPERTY('InstanceDefaultLogPath'));

    IF @dataPath IS NULL OR @logPath IS NULL
    BEGIN
        THROW 50001, N'無法取得SQL Server預設檔案路徑', 1;
    END;

    IF RIGHT(@dataPath, 1) <> N'\'
        SET @dataPath = @dataPath + N'\';

    IF RIGHT(@logPath, 1) <> N'\'
        SET @logPath = @logPath + N'\';

    -- 產生不重複的實體檔案名稱
    SET @fileId = REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', '');

    SET @dataFile = @dataPath + N'SocialDB_' + @fileId + N'.mdf';
    SET @logFile = @logPath + N'SocialDB_' + @fileId + N'_log.ldf';

    -- 建立資料庫
    SET @sql = N'CREATE DATABASE [SocialDB]
        ON PRIMARY (
            NAME = N''SocialDB_Data'',
            FILENAME = N' + @quote
                + REPLACE(@dataFile, @quote, @quote + @quote) + @quote
        + N')
        LOG ON (
            NAME = N''SocialDB_Log'',
            FILENAME = N' + @quote
                + REPLACE(@logFile, @quote, @quote + @quote) + @quote
        + N');';

    EXEC(@sql);
END;
'@

            # 建立資料庫連線帳號
            $loginSql = @'
IF SUSER_ID(N'social_app') IS NULL
BEGIN
    DECLARE @sql NVARCHAR(MAX);

    SET @sql = N'CREATE LOGIN [social_app] WITH PASSWORD = N'
        + QUOTENAME(@Password, '''')
        + N', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;';

    EXEC(@sql);
END;
'@

            Invoke-DatabaseSql `
                -Connection $master `
                -Sql $loginSql `
                -Password $dbPassword

        } finally {
            $master.Dispose()
        }

        # 確認資料庫帳號密碼正確
        $loginTest = Open-Database "master" -UseAppLogin
        $loginTest.Dispose()

        $database = Open-Database "SocialDB"

        try {
            # 依照檔案序號執行SQL
            $sqlFiles = Get-ChildItem $dbDir -Filter "*.sql" |
                Where-Object {
                    $_.Name -eq "01_CreateTables.sql" -or
                    $_.Name -match '^\d{2}_USP_.*\.sql$'
                } |
                Sort-Object Name

            if (-not ($sqlFiles | Where-Object { $_.Name -eq "01_CreateTables.sql" })) {
                throw "找不到資料表建立腳本"
            }

            foreach ($file in $sqlFiles) {

                Write-Host "執行 $($file.Name)"

                $content = Get-Content $file.FullName -Raw -Encoding UTF8
                $batches = $content -split '(?im)^\s*GO\s*$'

                foreach ($batch in $batches) {

                    if (-not [string]::IsNullOrWhiteSpace($batch)) {
                        Invoke-DatabaseSql `
                            -Connection $database `
                            -Sql $batch
                    }
                }
            }

            # 建立資料庫使用者及SP執行權限
            Invoke-DatabaseSql -Connection $database -Sql @'
IF DATABASE_PRINCIPAL_ID(N'social_app') IS NULL
BEGIN
    CREATE USER [social_app] FOR LOGIN [social_app];
END;

IF EXISTS (
    SELECT 1
    FROM sys.database_principals
    WHERE name = N'social_app'
      AND sid <> SUSER_SID(N'social_app')
)
BEGIN
    THROW 50001, N'資料庫使用者與登入帳號不一致', 1;
END;

GRANT EXECUTE ON SCHEMA::dbo TO [social_app];
'@

            # 檢查是否已有系統管理員
            $adminCount = Invoke-DatabaseSql `
                -Connection $database `
                -Sql "SELECT COUNT(*) FROM dbo.Users WHERE [Role] = 'ADMIN'" `
                -Scalar

            if ($adminCount -eq 0) {

                Write-Host "請設定系統管理員"

                $env:APP_ADMIN_PHONE = Read-Host "管理員手機號碼"
                $env:APP_ADMIN_EMAIL = Read-Host "管理員Email"

                $adminPassword = Read-Password "管理員密碼"
                $confirmPassword = Read-Password "再次輸入管理員密碼"

                if ($adminPassword -cne $confirmPassword) {
                    throw "兩次輸入的密碼不一致"
                }

                if ($adminPassword.Length -lt 8 -or
                    [System.Text.Encoding]::UTF8.GetByteCount($adminPassword) -gt 72) {
                    throw "管理員密碼至少8個字元且不可超過72 bytes"
                }

                $env:APP_ADMIN_PASSWORD = $adminPassword

            } else {
                Write-Host "系統管理員已存在，保留原有帳號"
            }

        } finally {
            $database.Dispose()
        }

        Write-Host "資料庫安裝完成"
    }

    # 確認資料庫連線
    $connection = Open-Database "SocialDB" -UseAppLogin
    $connection.Dispose()

    # 後端環境設定
    $env:DB_PASSWORD = $dbPassword
    $env:SERVER_ADDRESS = "127.0.0.1"
    $env:SERVER_PORT = "8080"

    # 驗證及啟動Nginx
    Push-Location $nginxDir

    try {
        & $nginxExe -t

        if ($LASTEXITCODE -ne 0) {
            throw "Nginx設定驗證失敗"
        }

        Start-Process `
            -FilePath $nginxExe `
            -WorkingDirectory $nginxDir

        $nginxStarted = $true

    } finally {
        Pop-Location
    }

    Write-Host "正在啟動Spring Boot..."
    Write-Host "網站網址：http://127.0.0.1:8000"
    Write-Host "按Ctrl+C停止系統"

    # 啟動後端及初始化管理員
    & java -jar $jarFile

    if ($LASTEXITCODE -ne 0) {
        throw "Spring Boot啟動或執行失敗"
    }

} finally {

    # 停止Nginx
    if ($nginxStarted) {

        Push-Location $nginxDir

        try {
            & $nginxExe -s quit
        } finally {
            Pop-Location
        }
    }

    # 清除暫存的環境變數
    Remove-Item Env:\DB_PASSWORD `
        -ErrorAction SilentlyContinue

    Remove-Item Env:\APP_ADMIN_PHONE `
        -ErrorAction SilentlyContinue

    Remove-Item Env:\APP_ADMIN_EMAIL `
        -ErrorAction SilentlyContinue

    Remove-Item Env:\APP_ADMIN_PASSWORD `
        -ErrorAction SilentlyContinue

    Remove-Item Env:\SERVER_ADDRESS `
        -ErrorAction SilentlyContinue

    Remove-Item Env:\SERVER_PORT `
        -ErrorAction SilentlyContinue

    Pop-Location
}