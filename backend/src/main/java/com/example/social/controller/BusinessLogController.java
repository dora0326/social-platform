package com.example.social.controller;

import com.example.social.model.BusinessLog;
import com.example.social.service.BusinessLogService;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

// 業務操作日誌 API
@RestController
@RequestMapping("/api/admin/logs")
public class BusinessLogController {

    private final BusinessLogService businessLogService;

    public BusinessLogController(BusinessLogService businessLogService) {
        this.businessLogService = businessLogService;
    }

    /**
     * 查詢業務操作日誌
     *
     * @param authentication 登入資訊
     * @return 業務操作日誌清單
     */
    @GetMapping
    public List<BusinessLog> getBusinessLogs(Authentication authentication) {
        return businessLogService.getBusinessLogs(authentication.getName());
    }
}