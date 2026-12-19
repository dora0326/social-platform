USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_CreatePost
    @UserId INT,
    @Content NVARCHAR(MAX),
    @ImageUrl NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @NewPostId INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 新增貼文
        INSERT INTO dbo.Posts (
            UserId,
            Content,
            ImageUrl
        )
        VALUES (
            @UserId,
            @Content,
            @ImageUrl
        );

        -- 取得新建立的貼文ID
        SET @NewPostId = CONVERT(INT, SCOPE_IDENTITY());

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
            'CREATE_POST',
            'POST',
            @NewPostId,
            N'新增貼文'
        );

        COMMIT TRANSACTION;

        SELECT @NewPostId AS PostId;

    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO