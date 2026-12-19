USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_RegisterUser
    @UserName NVARCHAR(50),
    @PhoneNumber VARCHAR(20),
    @Email NVARCHAR(255),
    @PasswordHash VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @NewUserId INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 新增一般會員
        INSERT INTO dbo.Users (
            UserName,
            PhoneNumber,
            Email,
            PasswordHash,
            [Role]
        )
        VALUES (
            @UserName,
            @PhoneNumber,
            LOWER(LTRIM(RTRIM(@Email))),
            @PasswordHash,
            'USER'
        );

        -- 取得新建立的會員ID
        SET @NewUserId = CONVERT(INT, SCOPE_IDENTITY());

        -- 新增業務操作紀錄
        INSERT INTO dbo.BusinessLog (
            UserId,
            [Action],
            TargetType,
            TargetId,
            [Description]
        )
        VALUES (
            @NewUserId,
            'REGISTER_USER',
            'USER',
            @NewUserId,
            N'會員註冊帳號'
        );

        COMMIT TRANSACTION;

        SELECT @NewUserId AS UserId;

    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO