USE SocialDB;
GO

CREATE OR ALTER PROCEDURE dbo.USP_CreateComment
    @UserId INT,
    @PostId INT,
    @Content NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @NewCommentId INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 新增貼文留言
        INSERT INTO dbo.Comments (
            UserId,
            PostId,
            Content
        )
        VALUES (
            @UserId,
            @PostId,
            @Content
        );

        -- 取得新建立的留言ID
        SET @NewCommentId = CONVERT(INT, SCOPE_IDENTITY());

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
            'CREATE_COMMENT',
            'COMMENT',
            @NewCommentId,
            CONCAT(N'新增留言，貼文ID：', @PostId)
        );

        COMMIT TRANSACTION;

        SELECT @NewCommentId AS CommentId;

    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO