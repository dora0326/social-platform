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
    SET XACT_ABORT ON;

    DECLARE @AffectedRows INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 修改自己的貼文及最後修改時間
        UPDATE dbo.Posts
        SET Content = @Content,
            ImageUrl = @ImageUrl,
            UpdateTime = SYSUTCDATETIME()
        WHERE PostId = @PostId
          AND UserId = @UserId;

        -- 取得修改筆數
        SET @AffectedRows = @@ROWCOUNT;

        -- 修改成功才新增業務操作紀錄
        IF @AffectedRows > 0
        BEGIN
            INSERT INTO dbo.BusinessLog (
                UserId,
                [Action],
                TargetType,
                TargetId,
                [Description]
            )
            VALUES (
                @UserId,
                'UPDATE_POST',
                'POST',
                @PostId,
                N'修改貼文'
            );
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