package com.example.social.dao;

import com.example.social.model.Comment;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;

// 留言資料存取
@Repository
public class CommentDao {

    private final JdbcTemplate jdbcTemplate;

    public CommentDao(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    /**
     * 查詢貼文留言
     *
     * @param postId 貼文ID
     * @return 留言清單
     */
    public List<Comment> findByPostId(int postId) {
        return jdbcTemplate.query("EXEC dbo.USP_GetComments ?",
            (rs, rowNum) -> new Comment(
                rs.getInt("CommentId"),
                rs.getInt("PostId"),
                rs.getInt("UserId"),
                rs.getString("UserName"),
                rs.getString("Content"),
                rs.getObject("createTime", LocalDateTime.class).toInstant(ZoneOffset.UTC)
            ),
            postId
        );
    }

    /**
     * 新增留言
     *
     * @param userId 會員ID
     * @param postId 貼文ID
     * @param content 留言內容
     * @return 新增的留言ID
     */
    public int create(int userId, int postId, String content) {
        return jdbcTemplate.queryForObject("EXEC dbo.USP_CreateComment ?, ?, ?", Integer.class, userId, postId, content);
    }
}