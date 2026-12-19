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

    -- 新增一般會員
    INSERT INTO dbo.Users (
        UserName,
        PhoneNumber,
        Email,
        PasswordHash,
        [Role]
    )
    OUTPUT INSERTED.UserId
    VALUES (
        @UserName,
        @PhoneNumber,
        LOWER(LTRIM(RTRIM(@Email))),
        @PasswordHash,
        'USER'
    );
END;
GO