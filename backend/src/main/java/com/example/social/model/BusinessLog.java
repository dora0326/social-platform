package com.example.social.model;

import java.time.Instant;

// 業務操作日誌
public record BusinessLog(
    long logId,             // 操作紀錄ID
    int userId,             // 操作者ID
    String userName,        // 操作者名稱
    String action,          // 操作類型
    String targetType,      // 操作對象類型
    int targetId,           // 操作對象ID
    String description,     // 操作說明
    Instant createdAt       // 操作時間
) {
}