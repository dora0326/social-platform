package com.example.social.model;

import java.time.Instant;

// 留言資料
public record Comment(
    int commentId,        // 留言ID
    int postId,           // 所屬貼文ID
    int userId,           // 留言者ID
    String userName,      // 留言者名稱
    String content,       // 留言內容
    Instant createdAt     // 留言時間
) {
}