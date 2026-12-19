USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_DeletePost
    @PostId INT,
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 確認是否為本人建立的貼文
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Posts WITH (UPDLOCK, HOLDLOCK)
            WHERE PostId = @PostId
              AND UserId = @UserId
        )
        BEGIN
            COMMIT TRANSACTION;
            SELECT 0 AS AffectedRows;
            RETURN;
        END;

        -- 刪除貼文底下的留言
        DELETE FROM dbo.Comments
        WHERE PostId = @PostId;

        -- 刪除貼文
        DELETE FROM dbo.Posts
        WHERE PostId = @PostId
          AND UserId = @UserId;

        -- 新增業務操作紀錄
        INSERT INTO dbo.BusinessLog (
            UserId,
            [Action],
            TargetType,
            TargetId,
            [Description]
        )
        VALUES (
            @UserId,
            'DELETE_POST',
            'POST',
            @PostId,
            N'刪除貼文及相關留言'
        );

        COMMIT TRANSACTION;

        SELECT 1 AS AffectedRows;

    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO