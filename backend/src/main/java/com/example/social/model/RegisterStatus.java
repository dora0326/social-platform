package com.example.social.model;

// 會員註冊檢查結果
public record RegisterStatus(
    boolean phoneRegistered,    // 手機號碼是否已註冊
    boolean emailRegistered     // 電子郵件是否已註冊
) {
}