package com.example.social.dto;

// 會員基本資料
public record UserResponse(
    int userId,             // 會員ID
    String userName,        // 會員名稱
    String phoneNumber,     // 手機號碼
    String email,           // 電子郵件
    String role             // 會員角色
) {
}