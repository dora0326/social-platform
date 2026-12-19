USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_GetBusinessLog
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- 確認是否為系統管理員
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Users
        WHERE UserId = @UserId
          AND [Role] = 'ADMIN'
    )
    BEGIN
        THROW 50002, N'無操作日誌查詢權限', 1;
    END;

    -- 查詢業務操作紀錄
    SELECT TOP (200)
        L.LogId,
        L.UserId,
        U.UserName,
        L.[Action],
        L.TargetType,
        L.TargetId,
        L.[Description],
        L.createTime
    FROM dbo.BusinessLog L
    LEFT JOIN dbo.Users U ON L.UserId = U.UserId
    ORDER BY L.createTime DESC, L.LogId DESC;
END;
GO