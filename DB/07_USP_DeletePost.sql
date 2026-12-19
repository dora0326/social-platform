USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_DeletePost
    @PostId INT,
    @UserId INT
AS
BEGIN
    --刪除貼文及其相關留言，使用 Transaction 確保兩張資料表異動的一致性
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @AffectedRows INT = 0;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- 確認貼文存在，且屬於目前使用者
        IF EXISTS (
            SELECT 1
            FROM dbo.Posts WITH (UPDLOCK, HOLDLOCK)
            WHERE PostId = @PostId
              AND UserId = @UserId
        )
        BEGIN
            -- 先刪除貼文下的留言
            DELETE FROM dbo.Comments
            WHERE PostId = @PostId;

            -- 再刪除貼文
            DELETE FROM dbo.Posts
            WHERE PostId = @PostId
              AND UserId = @UserId;

            SET @AffectedRows = @@ROWCOUNT;
        END;

        COMMIT TRANSACTION;

        SELECT @AffectedRows AS AffectedRows;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;
GO