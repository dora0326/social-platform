package com.example.social.service;

import com.example.social.common.AppException;
import com.example.social.dao.UserDao;
import com.example.social.dto.RegisterRequest;
import com.example.social.dto.UserResponse;
import com.example.social.model.User;

import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;

// 會員功能
@Service
public class UserService {

    private final UserDao userDao;
    private final PasswordEncoder passwordEncoder;

    public UserService(UserDao userDao, PasswordEncoder passwordEncoder) {
        this.userDao = userDao;
        this.passwordEncoder = passwordEncoder;
    }

    /**
     * 註冊會員
     *
     * @param request 註冊資料
     * @return 新增的會員ID
     */
    public int register(RegisterRequest request) {
        // 檢查手機號碼是否已註冊
        if (userDao.findByPhoneNumber(request.phoneNumber()).isPresent()) {
            throw new AppException(HttpStatus.CONFLICT, "此手機號碼已註冊");
        }

        // 檢查密碼長度
        if (request.password().getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new AppException(HttpStatus.BAD_REQUEST, "密碼長度超過限制");
        }

        // 將密碼雜湊後再存入資料庫
        String passwordHash = passwordEncoder.encode(request.password());

        try {
            return userDao.register(request.userName(), request.phoneNumber(), request.email(), passwordHash);
        } catch (DuplicateKeyException e) {
            throw new AppException(HttpStatus.CONFLICT, "此手機號碼已註冊");
        }
    }

    /**
     * 取得目前登入的會員資料
     *
     * @param phoneNumber 手機號碼
     * @return 會員資料
     */
    public User getCurrentUser(String phoneNumber) {
        return userDao.findByPhoneNumber(phoneNumber)
                .orElseThrow(() -> new AppException(HttpStatus.UNAUTHORIZED, "查無會員資料"));
    }

    /**
     * 取得會員基本資料
     *
     * @param phoneNumber 手機號碼
     * @return 會員基本資料
     */
    public UserResponse getProfile(String phoneNumber) {
        User user = getCurrentUser(phoneNumber);
        return new UserResponse(user.userId(), user.userName(), user.phoneNumber(), user.email());
    }
}