package com.example.social.dao;

import com.example.social.model.Post;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;

// 貼文資料存取
@Repository
public class PostDao {

    private final JdbcTemplate jdbcTemplate;

    public PostDao(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    /**
     * 查詢所有貼文
     *
     * @return 貼文清單
     */
    public List<Post> findAll() {
        return jdbcTemplate.query("EXEC dbo.USP_GetPosts", (rs, rowNum) -> {

            LocalDateTime updateTime = rs.getObject("UpdateTime", LocalDateTime.class);

            return new Post(
                rs.getInt("PostId"),
                rs.getInt("UserId"),
                rs.getString("UserName"),
                rs.getString("Content"),
                rs.getString("ImageUrl"),
                rs.getObject("createTime", LocalDateTime.class).toInstant(ZoneOffset.UTC),
                updateTime == null ? null : updateTime.toInstant(ZoneOffset.UTC)
            );
        });
    }

    /**
     * 新增貼文
     *
     * @param userId 會員ID
     * @param content 貼文內容
     * @param imageUrl 圖片網址
     * @return 新增的貼文ID
     */
    public int create(int userId, String content, String imageUrl) {
        return jdbcTemplate.queryForObject("EXEC dbo.USP_CreatePost ?, ?, ?", Integer.class, userId, content, imageUrl);
    }

    /**
     * 修改貼文
     *
     * @param postId 貼文ID
     * @param userId 會員ID
     * @param content 貼文內容
     * @param imageUrl 圖片網址
     * @return 影響筆數
     */
    public int update(int postId, int userId, String content, String imageUrl) {
        return jdbcTemplate.queryForObject("EXEC dbo.USP_UpdatePost ?, ?, ?, ?", Integer.class, postId, userId, content, imageUrl);
    }

    /**
     * 刪除貼文
     *
     * @param postId 貼文ID
     * @param userId 會員ID
     * @return 影響筆數
     */
    public int delete(int postId, int userId) {
        return jdbcTemplate.queryForObject("EXEC dbo.USP_DeletePost ?, ?", Integer.class, postId, userId);
    }
}