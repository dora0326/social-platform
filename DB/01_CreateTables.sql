USE SocialDB;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- 會員_資料表
    IF OBJECT_ID('dbo.Users', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Users (
            UserId INT IDENTITY(1,1) PRIMARY KEY,
            UserName NVARCHAR(50) NOT NULL,
            PhoneNumber VARCHAR(20) NOT NULL UNIQUE,
            Email NVARCHAR(255) NOT NULL,
            PasswordHash VARCHAR(255) NOT NULL,
            CoverImage NVARCHAR(500) NULL,
            Biography NVARCHAR(500) NULL,
            [Role] VARCHAR(10) NOT NULL
                CONSTRAINT DF_Users_Role DEFAULT ('USER')
                CONSTRAINT CK_Users_Role CHECK ([Role] IN ('USER', 'ADMIN'))
        );
    END;

    -- 會員_既有資料表新增角色
    IF COL_LENGTH('dbo.Users', 'Role') IS NULL
    BEGIN
        ALTER TABLE dbo.Users
        ADD [Role] VARCHAR(10) NOT NULL
            CONSTRAINT DF_Users_Role DEFAULT ('USER')
            CONSTRAINT CK_Users_Role CHECK ([Role] IN ('USER', 'ADMIN'));
    END;

    -- 會員_檢查是否有重複的電子郵件
    IF EXISTS (
        SELECT Email
        FROM dbo.Users
        GROUP BY Email
        HAVING COUNT(*) > 1
    )
    BEGIN
        THROW 50001, N'已有重複的電子郵件，請先確認會員資料', 1;
    END;

    -- 會員_Email不得重複
    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE object_id = OBJECT_ID('dbo.Users')
          AND name = 'UX_Users_Email'
    )
    BEGIN
        CREATE UNIQUE INDEX UX_Users_Email
        ON dbo.Users(Email);
    END;

    -- 貼文_資料表
    IF OBJECT_ID('dbo.Posts', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Posts (
            PostId INT IDENTITY(1,1) PRIMARY KEY,
            UserId INT NOT NULL,
            Content NVARCHAR(MAX) NOT NULL,
            ImageUrl NVARCHAR(500) NULL,
            CreatedAt DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
            UpdatedAt DATETIME2(3) NULL,

            CONSTRAINT FK_Posts_Users
                FOREIGN KEY (UserId)
                REFERENCES dbo.Users(UserId)
        );
    END;

    -- 貼文_既有資料表新增最後修改時間
    IF COL_LENGTH('dbo.Posts', 'UpdatedAt') IS NULL
    BEGIN
        ALTER TABLE dbo.Posts
        ADD UpdatedAt DATETIME2(3) NULL;
    END;

    -- 留言_資料表
    IF OBJECT_ID('dbo.Comments', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Comments (
            CommentId INT IDENTITY(1,1) PRIMARY KEY,
            UserId INT NOT NULL,
            PostId INT NOT NULL,
            Content NVARCHAR(MAX) NOT NULL,
            CreatedAt DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),

            CONSTRAINT FK_Comments_Users
                FOREIGN KEY (UserId)
                REFERENCES dbo.Users(UserId),

            CONSTRAINT FK_Comments_Posts
                FOREIGN KEY (PostId)
                REFERENCES dbo.Posts(PostId)
        );
    END;

    -- 操作紀錄_資料表
    IF OBJECT_ID('dbo.BusinessLog', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.BusinessLog (
            LogId BIGINT IDENTITY(1,1) PRIMARY KEY,
            UserId INT NOT NULL,
            [Action] VARCHAR(50) NOT NULL,
            TargetType VARCHAR(50) NOT NULL,
            TargetId INT NOT NULL,
            [Description] NVARCHAR(500) NULL,
            CreatedAt DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
        );
    END;

    -- 密碼重設_資料表
    IF OBJECT_ID('dbo.PasswordResetTokens', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.PasswordResetTokens (
            ResetId BIGINT IDENTITY(1,1) PRIMARY KEY,
            UserId INT NOT NULL,
            TokenHash CHAR(64) NOT NULL UNIQUE,
            ExpiredAt DATETIME2(3) NOT NULL,
            UsedAt DATETIME2(3) NULL,
            CreatedAt DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),

            CONSTRAINT FK_PasswordResetTokens_Users
                FOREIGN KEY (UserId)
                REFERENCES dbo.Users(UserId)
        );
    END;

    -- 貼文_建立會員ID索引
    IF NOT EXISTS (
        SELECT 1 FROM sys.indexes
        WHERE object_id = OBJECT_ID('dbo.Posts')
          AND name = 'IX_Posts_UserId'
    )
    BEGIN
        CREATE INDEX IX_Posts_UserId
        ON dbo.Posts(UserId);
    END;

    -- 留言_建立會員ID索引
    IF NOT EXISTS (
        SELECT 1 FROM sys.indexes
        WHERE object_id = OBJECT_ID('dbo.Comments')
          AND name = 'IX_Comments_UserId'
    )
    BEGIN
        CREATE INDEX IX_Comments_UserId
        ON dbo.Comments(UserId);
    END;

    -- 留言_建立貼文ID索引
    IF NOT EXISTS (
        SELECT 1 FROM sys.indexes
        WHERE object_id = OBJECT_ID('dbo.Comments')
          AND name = 'IX_Comments_PostId'
    )
    BEGIN
        CREATE INDEX IX_Comments_PostId
        ON dbo.Comments(PostId);
    END;

    -- 操作紀錄_建立操作時間索引
    IF NOT EXISTS (
        SELECT 1 FROM sys.indexes
        WHERE object_id = OBJECT_ID('dbo.BusinessLog')
          AND name = 'IX_BusinessLog_CreatedAt'
    )
    BEGIN
        CREATE INDEX IX_BusinessLog_CreatedAt
        ON dbo.BusinessLog(CreatedAt DESC);
    END;

    -- 密碼重設_建立會員ID索引
    IF NOT EXISTS (
        SELECT 1 FROM sys.indexes
        WHERE object_id = OBJECT_ID('dbo.PasswordResetTokens')
          AND name = 'IX_PasswordResetTokens_UserId'
    )
    BEGIN
        CREATE INDEX IX_PasswordResetTokens_UserId
        ON dbo.PasswordResetTokens(UserId);
    END;

    COMMIT TRANSACTION;

END TRY

BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO