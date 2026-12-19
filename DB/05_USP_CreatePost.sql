USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_CreatePost
    @UserId INT,
    @Content NVARCHAR(MAX),
    @ImageUrl NVARCHAR(500) = NULL
AS
BEGIN
    --新增貼文，並回傳新建立的 PostId
    SET NOCOUNT ON;

    INSERT INTO dbo.Posts (
        UserId,
        Content,
        ImageUrl
    )
    OUTPUT INSERTED.PostId
    VALUES (
        @UserId,
        @Content,
        @ImageUrl
    );
END;
GO