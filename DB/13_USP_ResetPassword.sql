USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_ResetPassword
    @TokenHash CHAR(64),
    @PasswordHash VARCHAR(255)
AS
BEGIN
    --確認 Token 是否有效、更新密碼及新增業務操作日誌
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @UserId INT;
    DECLARE @Now DATETIME2(3);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 依 Token 查詢會員ID
        SELECT @UserId = UserId
        FROM dbo.PasswordResetTokens
        WHERE TokenHash = @TokenHash;

        IF @UserId IS NULL
        BEGIN
            COMMIT TRANSACTION;
            SELECT 0 AS UserId;
            RETURN;
        END;

        -- 鎖定會員資料，避免同時重設密碼
        SELECT @UserId = UserId
        FROM dbo.Users WITH (UPDLOCK, HOLDLOCK)
        WHERE UserId = @UserId;

        SET @Now = SYSUTCDATETIME();

        -- 確認 Token 未使用且尚未過期
        UPDATE dbo.PasswordResetTokens
        SET UsedAt = @Now
        WHERE TokenHash = @TokenHash
          AND UserId = @UserId
          AND UsedAt IS NULL
          AND ExpiredAt > @Now;

        IF @@ROWCOUNT = 0
        BEGIN
            COMMIT TRANSACTION;
            SELECT 0 AS UserId;
            RETURN;
        END;

        -- 更新會員密碼
        UPDATE dbo.Users
        SET PasswordHash = @PasswordHash
        WHERE UserId = @UserId;

        -- 將其他尚未使用的 Token 設為失效
        UPDATE dbo.PasswordResetTokens
        SET ExpiredAt = @Now
        WHERE UserId = @UserId
          AND UsedAt IS NULL
          AND ExpiredAt > @Now;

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
            'RESET_PASSWORD',
            'USER',
            @UserId,
            N'會員重設密碼'
        );

        COMMIT TRANSACTION;

        SELECT @UserId AS UserId;

    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO