package com.example.social.common;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.event.Level;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

// 統一記錄 API 執行資訊
public class ApiLogFilter extends OncePerRequestFilter {

    private static final Logger log = LoggerFactory.getLogger(ApiLogFilter.class);

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        return !request.getRequestURI().startsWith("/api/");
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {

        long startTime = System.nanoTime();
        LoginUser beforeUser = getLoginUser();
        boolean failed = false;

        try {
            filterChain.doFilter(request, response);
        } catch (IOException | ServletException | RuntimeException e) {
            failed = true;
            throw e;
        } finally {

            long duration = (System.nanoTime() - startTime) / 1_000_000;
            int status = response.getStatus();

            if (failed && status < 400) {
                status = 500;
            }

            String method = request.getMethod();
            String path = request.getRequestURI().replaceAll("[\\r\\n]", "_");
            String action = getAction(method, path);

            // 取得實際操作者
            LoginUser user = getLoginUser();

            if ("LOGIN".equals(action) && status != 200) {
                user = null;
            } else if (user == null) {
                user = beforeUser;
            }

            String userId = user == null ? "ANONYMOUS" : String.valueOf(user.getUserId());
            String role = user == null ? "ANONYMOUS" : user.getRole();

            // 依回傳結果決定 Log 等級
            Level level = status >= 500 ? Level.ERROR : status >= 400 ? Level.WARN : Level.INFO;

            log.atLevel(level).log(
                "UserId={} Role={} Action={} Method={} API={} Status={} Duration={}ms",
                userId, role, action, method, path, status, duration
            );
        }
    }

    /**
     * 取得目前登入的會員
     *
     * @return 登入會員資訊
     */
    private LoginUser getLoginUser() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();

        if (authentication != null && authentication.isAuthenticated()
                && authentication.getPrincipal() instanceof LoginUser user) {
            return user;
        }

        return null;
    }

    /**
     * 依 API 路徑判斷操作類型
     *
     * @param method HTTP請求方式
     * @param path API路徑
     * @return 操作類型
     */
    private String getAction(String method, String path) {

        if (path.matches("/api/posts/[0-9]+/comments")) {
            return "POST".equals(method) ? "CREATE_COMMENT" : "GET_COMMENTS";
        }

        if (path.matches("/api/posts/[0-9]+")) {
            return switch (method) {
                case "PUT" -> "UPDATE_POST";
                case "DELETE" -> "DELETE_POST";
                default -> "API_REQUEST";
            };
        }

        return switch (method + " " + path) {
            case "GET /api/auth/csrf" -> "GET_CSRF";
            case "POST /api/auth/register" -> "REGISTER";
            case "POST /api/auth/login" -> "LOGIN";
            case "POST /api/auth/logout" -> "LOGOUT";
            case "GET /api/auth/me" -> "GET_PROFILE";
            case "GET /api/posts" -> "GET_POSTS";
            case "POST /api/posts" -> "CREATE_POST";
            case "GET /api/admin/logs" -> "GET_BUSINESS_LOG";
            case "POST /api/auth/forgot-password" -> "FORGOT_PASSWORD";
            case "POST /api/auth/reset-password" -> "RESET_PASSWORD";
            default -> "API_REQUEST";
        };
    }
}