package com.example.social.service;

import com.example.social.common.AppException;
import com.example.social.dao.PostDao;
import com.example.social.dto.PostRequest;
import com.example.social.model.Post;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.util.List;

// 貼文功能
@Service
public class PostService {

    private final PostDao postDao;
    private final UserService userService;

    public PostService(PostDao postDao, UserService userService) {
        this.postDao = postDao;
        this.userService = userService;
    }

    /**
     * 查詢所有貼文
     *
     * @return 貼文清單
     */
    public List<Post> getPosts() {
        return postDao.findAll();
    }

    /**
     * 新增貼文
     *
     * @param phoneNumber 手機號碼
     * @param request 貼文資料
     * @return 新增的貼文ID
     */
    public int create(String phoneNumber, PostRequest request) {
        int userId = userService.getCurrentUser(phoneNumber).userId();
        return postDao.create(userId, request.content(), request.imageUrl());
    }

    /**
     * 修改貼文
     *
     * @param postId 貼文ID
     * @param phoneNumber 手機號碼
     * @param request 貼文資料
     */
    public void update(int postId, String phoneNumber, PostRequest request) {
        int userId = userService.getCurrentUser(phoneNumber).userId();
        int affectedRows = postDao.update(postId, userId, request.content(), request.imageUrl());

        if (affectedRows == 0) {
            throw new AppException(HttpStatus.NOT_FOUND, "找不到貼文或無修改權限");
        }
    }

    /**
     * 刪除貼文
     *
     * @param postId 貼文ID
     * @param phoneNumber 手機號碼
     */
    public void delete(int postId, String phoneNumber) {
        int userId = userService.getCurrentUser(phoneNumber).userId();
        int affectedRows = postDao.delete(postId, userId);

        if (affectedRows == 0) {
            throw new AppException(HttpStatus.NOT_FOUND, "找不到貼文或無刪除權限");
        }
    }
}