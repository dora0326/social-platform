USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_GetComments
    @PostId INT
AS
BEGIN
    --查詢指定貼文下的留言及留言者名稱，按照留言時間由新到舊排序
    SET NOCOUNT ON;

    SELECT
        C.CommentId,
        C.PostId,
        C.UserId,
        U.UserName,
        C.Content,
        C.createTime
    FROM dbo.Comments C
    INNER JOIN dbo.Users U
        ON C.UserId = U.UserId
    WHERE C.PostId = @PostId
    ORDER BY C.createTime DESC, C.CommentId DESC;
END;
GO