USE SocialDB;
GO

-- 會員_資料表
CREATE TABLE dbo.Users (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    UserName NVARCHAR(50) NOT NULL,
    PhoneNumber VARCHAR(20) NOT NULL UNIQUE,
    Email NVARCHAR(255) NOT NULL,
    PasswordHash VARCHAR(255) NOT NULL,
    CoverImage NVARCHAR(500) NULL,
    Biography NVARCHAR(500) NULL
);
GO

-- 貼文_資料表
CREATE TABLE dbo.Posts (
    PostId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    Content NVARCHAR(MAX) NOT NULL,
    ImageUrl NVARCHAR(500) NULL,
    CreatedAt DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_Posts_Users
        FOREIGN KEY (UserId)
        REFERENCES dbo.Users(UserId)
);
GO

-- 留言_資料表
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
GO

-- 建立索引
CREATE INDEX IX_Posts_UserId
ON dbo.Posts(UserId);

CREATE INDEX IX_Comments_UserId
ON dbo.Comments(UserId);

CREATE INDEX IX_Comments_PostId
ON dbo.Comments(PostId);
GO