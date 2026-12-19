package com.example.social.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

// 會員註冊傳入資料
public record RegisterRequest(

    // 會員名稱
    @NotBlank(message = "請輸入會員名稱")
    @Size(max = 50, message = "會員名稱不可超過50字")
    String userName,

    // 手機號碼
    @NotBlank(message = "請輸入手機號碼")
    @Pattern(regexp = "^09[0-9]{8}$", message = "手機號碼格式錯誤")
    String phoneNumber,

    // 電子郵件
    @NotBlank(message = "請輸入電子郵件")
    @Email(message = "電子郵件格式錯誤")
    @Size(max = 255, message = "電子郵件長度超過限制")
    String email,

    // 密碼
    @NotBlank(message = "請輸入密碼")
    @Size(min = 8, max = 72, message = "密碼長度須為8至72字元")
    String password
) {
}