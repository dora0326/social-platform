package com.example.social.controller;

import com.example.social.dto.RegisterRequest;
import com.example.social.dto.UserResponse;
import com.example.social.dto.IdResponse;
import com.example.social.service.UserService;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

// 會員 API
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UserService userService;

    public AuthController(UserService userService) {
        this.userService = userService;
    }

    /**
     * 註冊會員
     *
     * @param request 註冊資料
     * @return 新增的會員ID
     */
    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public IdResponse register(@Valid @RequestBody RegisterRequest request) {
        return new IdResponse(userService.register(request));
    }

    /**
     * 取得目前登入的會員資料
     *
     * @param authentication 登入資訊
     * @return 會員基本資料
     */
    @GetMapping("/me")
    public UserResponse getProfile(Authentication authentication) {
        return userService.getProfile(authentication.getName());
    }

    /**
     * 取得 CSRF Token
     *
     * @param csrfToken 安全驗證資訊
     * @return Token 資料
     */
    @GetMapping("/csrf")
    public Map<String, String> getCsrfToken(CsrfToken csrfToken) {
        return Map.of("headerName", csrfToken.getHeaderName(), "token", csrfToken.getToken());
    }
}