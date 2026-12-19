package com.example.social.config;

import com.example.social.common.ApiLogFilter;
import com.example.social.common.LoginUser;
import com.example.social.dao.UserDao;

import jakarta.servlet.DispatcherType;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;

import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.core.session.SessionRegistry;
import org.springframework.security.core.session.SessionRegistryImpl;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.context.SecurityContextHolderFilter;
import org.springframework.security.web.session.HttpSessionEventPublisher;

import java.io.IOException;

// 系統安全性設定
@Configuration
public class SecurityConfig {

    // 密碼雜湊方式
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    // 管理會員登入狀態
    @Bean
    public SessionRegistry sessionRegistry() {
        return new SessionRegistryImpl();
    }

    @Bean
    public HttpSessionEventPublisher httpSessionEventPublisher() {
        return new HttpSessionEventPublisher();
    }

    // 依手機號碼取得登入資料
    @Bean
    public UserDetailsService userDetailsService(UserDao userDao) {
        return phoneNumber -> userDao.findByPhoneNumber(phoneNumber)
                .map(user -> new LoginUser(
                    user.userId(),
                    user.phoneNumber(),
                    user.passwordHash(),
                    user.role()
                ))
                .orElseThrow(() -> new UsernameNotFoundException("查無會員資料"));
    }

    // 設定 API 存取權限
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http, SessionRegistry sessionRegistry) throws Exception {

        http.authorizeHttpRequests(auth -> auth
                .dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
                .requestMatchers("/api/admin/**").hasRole("ADMIN")
                .requestMatchers(HttpMethod.GET, "/api/auth/csrf", "/api/posts", "/api/posts/*/comments").permitAll()
                .requestMatchers(HttpMethod.POST, "/api/auth/register", "/api/auth/login", "/api/auth/forgot-password", "/api/auth/reset-password").permitAll()
                .requestMatchers("/api/**").authenticated()
                .anyRequest().denyAll()
        );

        // 登入設定
        http.formLogin(login -> login
                .loginPage("/api/auth/login")
                .loginProcessingUrl("/api/auth/login")
                .usernameParameter("phoneNumber")
                .passwordParameter("password")
                .successHandler((request, response, authentication) -> response.setStatus(200))
                .failureHandler((request, response, exception) ->
                    writeMessage(response, 401, "密碼輸入錯誤"))
        );

        // 登出設定
        http.logout(logout -> logout
                .logoutUrl("/api/auth/logout")
                .invalidateHttpSession(true)
                .deleteCookies("JSESSIONID")
                .logoutSuccessHandler((request, response, authentication) -> response.setStatus(204))
        );

        // Session 管理
        http.sessionManagement(session -> session
                .maximumSessions(-1)
                .sessionRegistry(sessionRegistry)
                .expiredSessionStrategy(event ->
                    writeMessage(event.getResponse(), 401, "登入狀態已失效"))
        );

        // 統一處理安全驗證錯誤
        http.exceptionHandling(exception -> exception
                .authenticationEntryPoint((request, response, e) ->
                    writeMessage(response, 401, "請先登入"))
                .accessDeniedHandler((request, response, e) ->
                    writeMessage(response, 403, "無操作權限或安全驗證失敗"))
        );

        // 新增 API Log
        http.addFilterAfter(new ApiLogFilter(), SecurityContextHolderFilter.class);

        http.requestCache(cache -> cache.disable());

        return http.build();
    }

    /**
     * 回傳錯誤訊息
     *
     * @param response HTTP回應
     * @param status HTTP狀態碼
     * @param message 錯誤訊息
     */
    private void writeMessage(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json");
        response.getWriter().write("{\"message\":\"" + message + "\"}");
    }
}