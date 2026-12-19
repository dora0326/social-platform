package com.example.social.model;

import com.fasterxml.jackson.annotation.JsonFormat;
import java.time.Instant;

// 業務日誌資料
public record BusinessLog(
    long logId,             // 日誌ID
    int userId,             // 操作者ID
    String userName,        // 操作者名稱
    String action,          // 操作項目
    String targetType,      // 操作對象類型
    int targetId,           // 操作對象ID
    String description,     // 操作說明

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss.SSS", timezone = "UTC")
    Instant createTime      // 操作時間
) {
}