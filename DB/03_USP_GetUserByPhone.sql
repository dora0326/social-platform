USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_GetUserByPhone
    @PhoneNumber VARCHAR(20)
AS
BEGIN
    --依據手機號碼取得會員資料，供後端登入驗證使用
    SET NOCOUNT ON;

    SELECT
        UserId,
        UserName,
        PhoneNumber,
        Email,
        PasswordHash
    FROM dbo.Users
    WHERE PhoneNumber = @PhoneNumber;
END;
GO