package com.example.social.common;

import org.springframework.security.core.authority.AuthorityUtils;
import org.springframework.security.core.userdetails.User;

// 登入會員資訊
public class LoginUser extends User {

    private static final long serialVersionUID = 1L;

    private final int userId;
    private final String role;

    public LoginUser(int userId, String phoneNumber, String passwordHash, String role) {
        super(phoneNumber, passwordHash, AuthorityUtils.createAuthorityList("ROLE_" + role));
        this.userId = userId;
        this.role = role;
    }

    public int getUserId() {
        return userId;
    }

    public String getRole() {
        return role;
    }
}