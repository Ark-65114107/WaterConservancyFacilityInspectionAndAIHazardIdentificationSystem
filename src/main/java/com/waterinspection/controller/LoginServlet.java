package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.AppConstants;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.dto.UserSession;
import com.waterinspection.service.AuthService;
import com.waterinspection.util.ParamUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/api/auth/*")
public class LoginServlet extends BaseServlet {
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String path = path(request);
        if ("/current".equals(path)) {
            current(request, response);
            return;
        }
        writeError(response, 404, "接口不存在");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String path = path(request);
        if ("/login".equals(path)) {
            login(request, response);
            return;
        }
        if ("/logout".equals(path)) {
            logout(request, response);
            return;
        }
        writeError(response, 404, "接口不存在");
    }

    private void login(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            String username = ParamUtils.requireString(request, "username");
            String password = ParamUtils.requireString(request, "password");
            UserSession user = authService.login(username, password);
            HttpSession session = request.getSession(true);
            session.setAttribute(AppConstants.CURRENT_USER, user);
            session.setAttribute(AppConstants.CURRENT_USER_ID, user.getUserId());
            session.setAttribute(AppConstants.CURRENT_USER_ROLE, user.getRole());
            session.setAttribute(AppConstants.CURRENT_USER_NAME, user.getRealName());
            writeJson(response, ApiResponse.success("登录成功", user));
        } catch (IllegalArgumentException e) {
            writeError(response, 400, e.getMessage());
        }
    }

    private void logout(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        writeJson(response, ApiResponse.success("退出成功", null));
    }

    private void current(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null) {
            writeError(response, 401, "登录已过期，请重新登录");
            return;
        }
        Object currentUser = session.getAttribute(AppConstants.CURRENT_USER);
        if (currentUser == null) {
            writeError(response, 401, "登录已过期，请重新登录");
            return;
        }
        writeJson(response, ApiResponse.success(currentUser));
    }

    private String path(HttpServletRequest request) {
        String pathInfo = request.getPathInfo();
        return pathInfo == null ? "" : pathInfo;
    }
}
