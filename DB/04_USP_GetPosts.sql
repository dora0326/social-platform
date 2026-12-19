USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_GetPosts
AS
BEGIN
    SET NOCOUNT ON;

    -- 查詢所有貼文及發文者資料
    SELECT
        P.PostId,
        P.UserId,
        U.UserName,
        P.Content,
        P.ImageUrl,
        P.createTime,
        P.UpdateTime
    FROM dbo.Posts P
    INNER JOIN dbo.Users U ON P.UserId = U.UserId
    ORDER BY P.createTime DESC, P.PostId DESC;
END;
GO