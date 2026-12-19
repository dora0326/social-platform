package com.example.social.service;

import com.example.social.common.AppException;
import com.example.social.dao.BusinessLogDao;
import com.example.social.model.BusinessLog;
import com.example.social.model.User;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.util.List;

// 業務操作日誌功能
@Service
public class BusinessLogService {

    private final BusinessLogDao businessLogDao;
    private final UserService userService;

    public BusinessLogService(BusinessLogDao businessLogDao, UserService userService) {
        this.businessLogDao = businessLogDao;
        this.userService = userService;
    }

    /**
     * 查詢業務操作日誌
     *
     * @param phoneNumber 管理員手機號碼
     * @return 業務操作日誌清單
     */
    public List<BusinessLog> getBusinessLogs(String phoneNumber) {
        User user = userService.getCurrentUser(phoneNumber);

        // 確認是否為系統管理員
        if (!"ADMIN".equals(user.role())) {
            throw new AppException(HttpStatus.FORBIDDEN, "無業務日誌查詢權限");
        }

        return businessLogDao.findAll(user.userId());
    }
}