USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_RegisterUser
    @UserName NVARCHAR(50),
    @PhoneNumber VARCHAR(20),
    @Email NVARCHAR(255),
    @PasswordHash VARCHAR(255)
AS
BEGIN
    -- 新增會員，回傳建立的UserId
    SET NOCOUNT ON;

    INSERT INTO dbo.Users (
        UserName,
        PhoneNumber,
        Email,
        PasswordHash
    )
    OUTPUT INSERTED.UserId
    VALUES (
        @UserName,
        @PhoneNumber,
        @Email,
        @PasswordHash
    );
END;
GO