package com.example.social.dto;

// 會員資料回傳格式
public record UserResponse(
    int userId,          // 會員ID
    String userName,     // 會員名稱
    String phoneNumber,  // 手機號碼
    String email         // 電子郵件
) {
}