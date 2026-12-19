USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_CheckRegisteredUser
    @PhoneNumber VARCHAR(20),
    @Email NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    -- 檢查手機號碼及 Email 是否已註冊
    SELECT
        CAST(CASE WHEN EXISTS (
            SELECT 1
            FROM dbo.Users
            WHERE PhoneNumber = @PhoneNumber
        ) THEN 1 ELSE 0 END AS BIT) AS IsPhoneRegistered,

        CAST(CASE WHEN EXISTS (
            SELECT 1
            FROM dbo.Users
            WHERE LOWER(LTRIM(RTRIM(Email))) = LOWER(LTRIM(RTRIM(@Email)))
        ) THEN 1 ELSE 0 END AS BIT) AS IsEmailRegistered;
END;
GO