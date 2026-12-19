package com.example.social.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

// 新增及修改貼文的傳入資料
public record PostRequest(

    // 貼文內容
    @NotBlank(message = "請輸入貼文內容")
    @Size(max = 2000, message = "貼文內容不可超過2000字")
    String content,

    // 圖片網址
    @Size(max = 500, message = "圖片網址過長")
    @Pattern(regexp = "^(https?://\\S+)?$", message = "圖片網址格式錯誤")
    String imageUrl
) {
}