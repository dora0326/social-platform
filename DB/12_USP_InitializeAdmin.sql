USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_InitializeAdmin
    @PhoneNumber VARCHAR(20),
    @Email NVARCHAR(255),
    @PasswordHash VARCHAR(255)
AS
BEGIN
    --建立管理員
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 已有系統管理員時不再建立
        IF EXISTS (
            SELECT 1
            FROM dbo.Users WITH (TABLOCKX, HOLDLOCK)
            WHERE [Role] = 'ADMIN'
        )
        BEGIN
            COMMIT TRANSACTION;
            SELECT 0 AS Result;
            RETURN;
        END;

        -- 確認管理員初始化資料
        IF NULLIF(@PhoneNumber, '') IS NULL
           OR NULLIF(@Email, '') IS NULL
           OR NULLIF(@PasswordHash, '') IS NULL
        BEGIN
            COMMIT TRANSACTION;
            SELECT -1 AS Result;
            RETURN;
        END;

        -- 檢查手機號碼及 Email 是否重複
        IF EXISTS (
            SELECT 1
            FROM dbo.Users
            WHERE PhoneNumber = @PhoneNumber
               OR LOWER(LTRIM(RTRIM(Email))) = LOWER(LTRIM(RTRIM(@Email)))
        )
        BEGIN
            COMMIT TRANSACTION;
            SELECT -2 AS Result;
            RETURN;
        END;

        -- 建立系統管理員
        INSERT INTO dbo.Users (
            UserName,
            PhoneNumber,
            Email,
            PasswordHash,
            [Role]
        )
        VALUES (
            N'Admin',
            @PhoneNumber,
            LOWER(LTRIM(RTRIM(@Email))),
            @PasswordHash,
            'ADMIN'
        );

        COMMIT TRANSACTION;

        SELECT 1 AS Result;

    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO