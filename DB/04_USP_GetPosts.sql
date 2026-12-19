USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_GetPosts
AS
BEGIN
    --取得所有貼文及發文者名稱，按照發文時間由新到舊排序
    SET NOCOUNT ON;

    SELECT
        P.PostId,
        P.UserId,
        U.UserName,
        P.Content,
        P.ImageUrl,
        P.CreatedAt
    FROM dbo.Posts P
    INNER JOIN dbo.Users U
        ON P.UserId = U.UserId
    ORDER BY P.CreatedAt DESC, P.PostId DESC;
END;
GO