USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_UpdatePost
    @PostId INT,
    @UserId INT,
    @Content NVARCHAR(MAX),
    @ImageUrl NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;

    -- 修改自己的貼文及最後修改時間
    UPDATE dbo.Posts
    SET Content = @Content,
        ImageUrl = @ImageUrl,
        UpdateTime = SYSUTCDATETIME()
    WHERE PostId = @PostId
      AND UserId = @UserId;

    SELECT @@ROWCOUNT AS AffectedRows;
END;
GO