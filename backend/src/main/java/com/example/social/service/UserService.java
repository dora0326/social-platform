package com.example.social.service;

import com.example.social.common.AppException;
import com.example.social.dao.UserDao;
import com.example.social.dto.RegisterRequest;
import com.example.social.dto.UserResponse;
import com.example.social.model.User;
import com.example.social.model.RegisterStatus;

import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.util.Locale;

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
        String email = request.email().trim().toLowerCase(Locale.ROOT);

        // 檢查手機號碼及 Email 是否已註冊
        checkRegistration(request.phoneNumber(), email);

        // 檢查密碼長度
        if (request.password().getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new AppException(HttpStatus.BAD_REQUEST, "密碼長度超過限制");
        }

        // 將密碼雜湊後再存入資料庫
        String passwordHash = passwordEncoder.encode(request.password());

        try {
            return userDao.register(request.userName(), request.phoneNumber(), email, passwordHash);
        } catch (DuplicateKeyException e) {
            checkRegistration(request.phoneNumber(), email);
            throw new AppException(HttpStatus.CONFLICT, "會員資料已重複");
        }
    }

    /**
     * 檢查會員資料是否重複
     *
     * @param phoneNumber 手機號碼
     * @param email 電子郵件
     */
    private void checkRegistration(String phoneNumber, String email) {
        RegisterStatus status = userDao.checkRegistration(phoneNumber, email);

        if (status.phoneRegistered() && status.emailRegistered()) {
            throw new AppException(HttpStatus.CONFLICT, "此手機號碼及電子郵件皆已註冊");
        }

        if (status.phoneRegistered()) {
            throw new AppException(HttpStatus.CONFLICT, "此手機號碼已註冊");
        }

        if (status.emailRegistered()) {
            throw new AppException(HttpStatus.CONFLICT, "此電子郵件已註冊");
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
        return new UserResponse(user.userId(), user.userName(), user.phoneNumber(), user.email(), user.role());
    }
}