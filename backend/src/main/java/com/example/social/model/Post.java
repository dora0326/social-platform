package com.example.social.model;

import java.time.Instant;

// 貼文資料
public record Post(
    int postId,          // 貼文ID
    int userId,          // 發文者ID
    String userName,     // 發文者名稱
    String content,      // 貼文內容
    String imageUrl,     // 貼文圖片網址
    Instant createdAt    // 發文時間
) {
}