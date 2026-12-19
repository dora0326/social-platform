USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_CreatePasswordResetToken
    @PhoneNumber VARCHAR(20),
    @Email NVARCHAR(255),
    @TokenHash CHAR(64)
AS
BEGIN
    --確認會員資料及產生密碼重設紀錄
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @UserId INT;
    DECLARE @Now DATETIME2(3);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 確認手機號碼及 Email 是否相符
        SELECT @UserId = UserId
        FROM dbo.Users WITH (UPDLOCK, HOLDLOCK)
        WHERE PhoneNumber = @PhoneNumber
          AND LOWER(LTRIM(RTRIM(Email))) = LOWER(LTRIM(RTRIM(@Email)));

        IF @UserId IS NULL
        BEGIN
            COMMIT TRANSACTION;
            SELECT CAST(0 AS BIT) AS Created;
            RETURN;
        END;

        SET @Now = SYSUTCDATETIME();

        -- 限制一分鐘內不得重複申請
        IF EXISTS (
            SELECT 1
            FROM dbo.PasswordResetTokens
            WHERE UserId = @UserId
              AND CreatedAt > DATEADD(MINUTE, -1, @Now)
        )
        BEGIN
            COMMIT TRANSACTION;
            SELECT CAST(0 AS BIT) AS Created;
            RETURN;
        END;

        -- 將原本未使用的 Token 設為失效
        UPDATE dbo.PasswordResetTokens
        SET ExpiredAt = @Now
        WHERE UserId = @UserId
          AND UsedAt IS NULL
          AND ExpiredAt > @Now;

        -- 新增密碼重設紀錄，有效期限十分鐘
        INSERT INTO dbo.PasswordResetTokens (
            UserId,
            TokenHash,
            ExpiredAt,
            CreatedAt
        )
        VALUES (
            @UserId,
            @TokenHash,
            DATEADD(MINUTE, 10, @Now),
            @Now
        );

        COMMIT TRANSACTION;

        SELECT CAST(1 AS BIT) AS Created;

    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO