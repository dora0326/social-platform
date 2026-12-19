package com.example.social.model;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonProperty;
import java.time.Instant;

// 貼文資料
public record Post(
    int postId,             // 貼文ID
    int userId,             // 會員ID
    String userName,        // 發文者名稱
    String content,         // 貼文內容
    String imageUrl,        // 貼文圖片

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss.SSS", timezone = "UTC")
    Instant createTime,     // 新增時間

    @JsonProperty("UpdateTime")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss.SSS", timezone = "UTC")
    Instant updateTime      // 最後修改時間
) {
}