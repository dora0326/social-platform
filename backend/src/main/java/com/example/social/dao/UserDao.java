package com.example.social.dao;

import com.example.social.model.User;
import com.example.social.model.RegisterStatus;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Optional;

// 會員資料存取
@Repository
public class UserDao {

    private final JdbcTemplate jdbcTemplate;

    public UserDao(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    /**
     * 新增會員
     *
     * @param userName 會員名稱
     * @param phoneNumber 手機號碼
     * @param email 電子郵件
     * @param passwordHash 雜湊後的密碼
     * @return 新增的會員ID
     */
    public int register(String userName, String phoneNumber, String email, String passwordHash) {
        return jdbcTemplate.queryForObject("EXEC dbo.USP_RegisterUser ?, ?, ?, ?", Integer.class, userName, phoneNumber, email, passwordHash);
    }

    /**
     * 依手機號碼查詢會員資料
     *
     * @param phoneNumber 手機號碼
     * @return 會員資料，查無資料時回傳空值
     */
    public Optional<User> findByPhoneNumber(String phoneNumber) {
        return jdbcTemplate.query("EXEC dbo.USP_GetUserByPhone ?",
            (rs, rowNum) -> new User(
                rs.getInt("UserId"),
                rs.getString("UserName"),
                rs.getString("PhoneNumber"),
                rs.getString("Email"),
                rs.getString("PasswordHash"),
                rs.getString("Role")
            ),
            phoneNumber
        ).stream().findFirst();
    }

    /**
     * 檢查手機號碼及 Email 是否已註冊
     *
     * @param phoneNumber 手機號碼
     * @param email 電子郵件
     * @return 註冊檢查結果
     */
    public RegisterStatus checkRegistration(String phoneNumber, String email) {
        return jdbcTemplate.queryForObject("EXEC dbo.USP_CheckRegisteredUser ?, ?",
            (rs, rowNum) -> new RegisterStatus(
                rs.getBoolean("IsPhoneRegistered"),
                rs.getBoolean("IsEmailRegistered")
            ),
            phoneNumber, email
        );
    }

    /**
     * 初始化系統管理員
     *
     * @param phoneNumber 手機號碼
     * @param email 電子郵件
     * @param passwordHash 雜湊後的密碼
     * @return 初始化結果
     */
    public int initializeAdmin(String phoneNumber, String email, String passwordHash) {
        return jdbcTemplate.queryForObject("EXEC dbo.USP_InitializeAdmin ?, ?, ?", Integer.class, phoneNumber, email, passwordHash);
    }
}