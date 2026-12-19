package com.example.social.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

// 新增留言的傳入資料
public record CommentRequest(

    // 留言內容
    @NotBlank(message = "請輸入留言內容")
    @Size(max = 1000, message = "留言內容不可超過1000字")
    String content
) {
}