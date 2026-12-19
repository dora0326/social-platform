USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_GetUserByPhone
    @PhoneNumber VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    -- 依手機號碼查詢會員資料
    SELECT
        UserId,
        UserName,
        PhoneNumber,
        Email,
        PasswordHash,
        [Role]
    FROM dbo.Users
    WHERE PhoneNumber = @PhoneNumber;
END;
GO