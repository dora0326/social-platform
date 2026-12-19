package com.example.social.config;

import com.example.social.dao.UserDao;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

// 系統安全性設定
@Configuration
public class SecurityConfig {

    // 密碼雜湊方式
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    // 依手機號碼取得登入資料
    @Bean
    public UserDetailsService userDetailsService(UserDao userDao) {
        return phoneNumber -> userDao.findByPhoneNumber(phoneNumber)
                .map(user -> User.withUsername(user.phoneNumber())
                        .password(user.passwordHash())
                        .roles("USER")
                        .build())
                .orElseThrow(() -> new UsernameNotFoundException("查無會員資料"));
    }

    // 設定 API 存取權限
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {

        http.authorizeHttpRequests(auth -> auth
                .requestMatchers(HttpMethod.GET, "/api/auth/csrf", "/api/posts", "/api/posts/*/comments").permitAll()
                .requestMatchers(HttpMethod.POST, "/api/auth/register", "/api/auth/login").permitAll()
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
                .failureHandler((request, response, exception) -> response.setStatus(401))
        );

        // 登出設定
        http.logout(logout -> logout
                .logoutUrl("/api/auth/logout")
                .invalidateHttpSession(true)
                .deleteCookies("JSESSIONID")
                .logoutSuccessHandler((request, response, authentication) -> response.setStatus(204))
        );

        // 未登入或無權限時回傳錯誤代碼
        http.exceptionHandling(exception -> exception
                .authenticationEntryPoint((request, response, e) -> response.setStatus(401))
                .accessDeniedHandler((request, response, e) -> response.setStatus(403))
        );

        http.requestCache(cache -> cache.disable());

        return http.build();
    }
}