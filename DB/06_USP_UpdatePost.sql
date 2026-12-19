USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_UpdatePost
    @PostId INT,
    @UserId INT,
    @Content NVARCHAR(MAX),
    @ImageUrl NVARCHAR(500) = NULL
AS
BEGIN
    --修改貼文，限制只有貼文擁有者可以修改
    SET NOCOUNT ON;

    UPDATE dbo.Posts
    SET Content = @Content,
        ImageUrl = @ImageUrl
    WHERE PostId = @PostId
      AND UserId = @UserId;

    SELECT @@ROWCOUNT AS AffectedRows;
END;
GO