package com.example.social.controller;

import com.example.social.dto.IdResponse;
import com.example.social.dto.PostRequest;
import com.example.social.model.Post;
import com.example.social.service.PostService;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

// 貼文 API
@RestController
@RequestMapping("/api/posts")
public class PostController {

    private final PostService postService;

    public PostController(PostService postService) {
        this.postService = postService;
    }

    /**
     * 查詢所有貼文
     *
     * @return 貼文清單
     */
    @GetMapping
    public List<Post> getPosts() {
        return postService.getPosts();
    }

    /**
     * 新增貼文
     *
     * @param request 貼文資料
     * @param authentication 登入資訊
     * @return 新增的貼文ID
     */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public IdResponse create(@Valid @RequestBody PostRequest request, Authentication authentication) {
        return new IdResponse(postService.create(authentication.getName(), request));
    }

    /**
     * 修改貼文
     *
     * @param postId 貼文ID
     * @param request 貼文資料
     * @param authentication 登入資訊
     */
    @PutMapping("/{postId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void update(@PathVariable("postId") int postId, @Valid @RequestBody PostRequest request, Authentication authentication) {
        postService.update(postId, authentication.getName(), request);
    }

    /**
     * 刪除貼文
     *
     * @param postId 貼文ID
     * @param authentication 登入資訊
     */
    @DeleteMapping("/{postId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable("postId") int postId, Authentication authentication) {
        postService.delete(postId, authentication.getName());
    }
}