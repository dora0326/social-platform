package com.example.social.service;

import com.example.social.dao.CommentDao;
import com.example.social.dto.CommentRequest;
import com.example.social.model.Comment;

import org.springframework.stereotype.Service;

import java.util.List;

// 留言功能
@Service
public class CommentService {

    private final CommentDao commentDao;
    private final UserService userService;

    public CommentService(CommentDao commentDao, UserService userService) {
        this.commentDao = commentDao;
        this.userService = userService;
    }

    /**
     * 查詢貼文留言
     *
     * @param postId 貼文ID
     * @return 留言清單
     */
    public List<Comment> getComments(int postId) {
        return commentDao.findByPostId(postId);
    }

    /**
     * 新增留言
     *
     * @param postId 貼文ID
     * @param phoneNumber 手機號碼
     * @param request 留言資料
     * @return 新增的留言ID
     */
    public int create(int postId, String phoneNumber, CommentRequest request) {
        int userId = userService.getCurrentUser(phoneNumber).userId();
        return commentDao.create(userId, postId, request.content());
    }
}