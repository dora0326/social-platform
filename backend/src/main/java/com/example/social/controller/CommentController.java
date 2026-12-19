package com.example.social.controller;

import com.example.social.dto.CommentRequest;
import com.example.social.dto.IdResponse;
import com.example.social.model.Comment;
import com.example.social.service.CommentService;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

// 留言 API
@RestController
@RequestMapping("/api/posts/{postId}/comments")
public class CommentController {

    private final CommentService commentService;

    public CommentController(CommentService commentService) {
        this.commentService = commentService;
    }

    /**
     * 查詢貼文留言
     *
     * @param postId 貼文ID
     * @return 留言清單
     */
    @GetMapping
    public List<Comment> getComments(@PathVariable("postId") int postId) {
        return commentService.getComments(postId);
    }

    /**
     * 新增留言
     *
     * @param postId 貼文ID
     * @param request 留言資料
     * @param authentication 登入資訊
     * @return 新增的留言ID
     */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public IdResponse create(@PathVariable("postId") int postId, @Valid @RequestBody CommentRequest request, Authentication authentication) {
        return new IdResponse(commentService.create(postId, authentication.getName(), request));
    }
}