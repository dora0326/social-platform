package com.example.social.dao;

import com.example.social.model.BusinessLog;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;

// 業務操作日誌存取
@Repository
public class BusinessLogDao {

    private final JdbcTemplate jdbcTemplate;

    public BusinessLogDao(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    /**
     * 查詢業務操作日誌
     *
     * @param userId 管理員ID
     * @return 業務操作日誌清單
     */
    public List<BusinessLog> findAll(int userId) {
        return jdbcTemplate.query("EXEC dbo.USP_GetBusinessLog ?",
            (rs, rowNum) -> new BusinessLog(
                rs.getLong("LogId"),
                rs.getInt("UserId"),
                rs.getString("UserName"),
                rs.getString("Action"),
                rs.getString("TargetType"),
                rs.getInt("TargetId"),
                rs.getString("Description"),
                rs.getObject("CreatedAt", LocalDateTime.class).toInstant(ZoneOffset.UTC)
            ),
            userId
        );
    }
}