package com.example.social.dao;

import com.example.social.model.User;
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
        return jdbcTemplate.queryForObject("EXEC dbo.USP_RegisterUser ?, ?, ?, ?", Integer.class, userName, phoneNumber, email, passwordHash );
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
                rs.getString("PasswordHash")
            ),
            phoneNumber
        ).stream().findFirst();
    }
}