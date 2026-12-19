package com.example.social.dao;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import com.example.social.model.Comment;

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
     * 依貼文ID查詢留言
     *
     * @param postId 貼文ID
     * @return 留言列表
     */
    public List<Comment> findByPostId(int postId) {
        return jdbcTemplate.query("EXEC dbo.USP_GetComments ?",
            (rs, rowNum) -> new Comment(
                rs.getInt("CommentId"),
                rs.getInt("PostId"),
                rs.getInt("UserId"),
                rs.getString("UserName"),
                rs.getString("Content"),
                rs.getObject("CreatedAt", LocalDateTime.class).toInstant(ZoneOffset.UTC)
            ),
            postId
        );
    }

    /**
     * 新增留言
     *
     * @param userId 留言者ID
     * @param postId 貼文ID
     * @param content 留言內容
     * @return 新增的留言ID
     */
    public int create(int userId, int postId, String content) {
        return jdbcTemplate.queryForObject("EXEC dbo.USP_CreateComment ?, ?, ?", Integer.class, userId, postId, content);
    }
}