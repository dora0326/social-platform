package com.example.social.model;

import java.time.Instant;

// 貼文資料
public record Post(
    int postId,             // 貼文ID
    int userId,             // 會員ID
    String userName,        // 發文者名稱
    String content,         // 貼文內容
    String imageUrl,        // 圖片網址
    Instant createdAt,      // 建立時間
    Instant updatedAt       // 最後修改時間
) {
}