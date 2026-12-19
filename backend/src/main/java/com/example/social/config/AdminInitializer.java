package com.example.social.config;

import com.example.social.dao.UserDao;

import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.env.Environment;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.nio.charset.StandardCharsets;
import java.util.Locale;

// 系統管理員初始化
@Component
public class AdminInitializer implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminInitializer.class);

    private final UserDao userDao;
    private final PasswordEncoder passwordEncoder;
    private final Environment environment;

    public AdminInitializer(UserDao userDao, PasswordEncoder passwordEncoder, Environment environment) {
        this.userDao = userDao;
        this.passwordEncoder = passwordEncoder;
        this.environment = environment;
    }

    @Override
    public void run(ApplicationArguments args) {

        // 確認是否已建立系統管理員
        int result = userDao.initializeAdmin("", "", "");

        if (result == 0) {
            log.info("系統管理員已完成初始化");
            return;
        }

        // 取得安裝者輸入的管理員資料
        String phoneNumber = environment.getProperty("APP_ADMIN_PHONE", "").trim();
        String email = environment.getProperty("APP_ADMIN_EMAIL", "").trim().toLowerCase(Locale.ROOT);
        String password = environment.getProperty("APP_ADMIN_PASSWORD", "");

        // 驗證管理員資料
        if (!phoneNumber.matches("^09[0-9]{8}$")) {
            throw new IllegalStateException("請設定有效的系統管理員手機號碼");
        }

        if (email.length() > 255 || !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new IllegalStateException("請設定有效的系統管理員電子郵件");
        }

        if (password.length() < 8 || password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new IllegalStateException("請設定符合長度限制的管理員密碼");
        }

        // 將密碼雜湊後建立系統管理員
        String passwordHash = passwordEncoder.encode(password);
        result = userDao.initializeAdmin(phoneNumber, email, passwordHash);

        if (result == 1 || result == 0) {
            log.info("系統管理員初始化完成");
        } else if (result == -2) {
            throw new IllegalStateException("管理員手機號碼或電子郵件已被使用");
        } else {
            throw new IllegalStateException("系統管理員初始化失敗");
        }
    }
}