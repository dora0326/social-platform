USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_CreateComment
    @UserId INT,
    @PostId INT,
    @Content NVARCHAR(MAX)
AS
BEGIN
    --新增指定貼文的留言，並回傳新建立的 CommentId
    SET NOCOUNT ON;

    INSERT INTO dbo.Comments (
        UserId,
        PostId,
        Content
    )
    OUTPUT INSERTED.CommentId
    VALUES (
        @UserId,
        @PostId,
        @Content
    );
END;
GO