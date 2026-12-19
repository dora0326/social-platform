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
     * @return 貼文列表
     */
    public List<Post> findAll() {
        return jdbcTemplate.query("EXEC dbo.USP_GetPosts",
            (rs, rowNum) -> new Post(
                rs.getInt("PostId"),
                rs.getInt("UserId"),
                rs.getString("UserName"),
                rs.getString("Content"),
                rs.getString("ImageUrl"),
                rs.getObject("CreatedAt", LocalDateTime.class).toInstant(ZoneOffset.UTC)
            )
        );
    }

    /**
     * 新增貼文
     *
     * @param userId 發文者ID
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
     * @param userId 目前登入的會員ID
     * @param content 修改後的貼文內容
     * @param imageUrl 修改後的圖片網址
     * @return 異動筆數
     */
    public int update(int postId, int userId, String content, String imageUrl) {
        return jdbcTemplate.queryForObject("EXEC dbo.USP_UpdatePost ?, ?, ?, ?", Integer.class, postId, userId, content, imageUrl);
    }

    /**
     * 刪除貼文及相關留言
     *
     * @param postId 貼文ID
     * @param userId 目前登入的會員ID
     * @return 刪除的貼文筆數
     */
    public int delete(int postId, int userId) {
        // 由SP透過Transaction處理刪除
        return jdbcTemplate.queryForObject("EXEC dbo.USP_DeletePost ?, ?", Integer.class, postId, userId);
    }
}