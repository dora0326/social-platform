package com.example.social.model;

// 會員資料
public record User(
    int userId,             // 會員ID
    String userName,        // 會員名稱
    String phoneNumber,     // 手機號碼
    String email,           // 電子郵件
    String passwordHash,    // 雜湊後的密碼
    String role             // 會員角色
) {
}