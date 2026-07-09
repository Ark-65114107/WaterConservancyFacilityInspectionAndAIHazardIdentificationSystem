package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.dto.UserSession;
import com.waterinspection.service.UserManagementService;
import com.waterinspection.util.ParamUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/api/users/*")
public class UserManagementServlet extends BaseServlet {
    private final UserManagementService userService = new UserManagementService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            UserSession operator = requireCurrentUser(request);
            String path = path(request);
            if ("".equals(path) || "/".equals(path)) {
                list(request, response, operator);
                return;
            }
            if ("/detail".equals(path)) {
                detail(request, response, operator);
                return;
            }
            writeError(response, 404, "接口不存在");
        } catch (Exception e) {
            handleException(response, e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            UserSession operator = requireCurrentUser(request);
            String path = path(request);
            if ("/create".equals(path)) {
                create(request, response, operator);
                return;
            }
            if ("/update".equals(path)) {
                update(request, response, operator);
                return;
            }
            if ("/enable".equals(path)) {
                enable(request, response, operator);
                return;
            }
            if ("/disable".equals(path)) {
                disable(request, response, operator);
                return;
            }
            if ("/reset-password".equals(path)) {
                resetPassword(request, response, operator);
                return;
            }
            writeError(response, 404, "接口不存在");
        } catch (Exception e) {
            handleException(response, e);
        }
    }

    private void list(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success(userService.listUsers(operator,
                ParamUtils.getString(request, "keyword"),
                ParamUtils.getString(request, "role"),
                ParamUtils.getString(request, "status"),
                ParamUtils.pageNo(request),
                ParamUtils.pageSize(request))));
    }

    private void detail(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        long id = ParamUtils.requireLong(request, "id");
        writeJson(response, ApiResponse.success(userService.getUser(operator, id)));
    }

    private void create(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("用户创建成功", userService.createUser(operator,
                ParamUtils.requireString(request, "username"),
                ParamUtils.requireString(request, "password"),
                ParamUtils.requireString(request, "realName"),
                ParamUtils.requireString(request, "role"),
                ParamUtils.getString(request, "phone"))));
    }

    private void update(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("用户更新成功", userService.updateUser(operator,
                ParamUtils.requireLong(request, "id"),
                ParamUtils.requireString(request, "username"),
                ParamUtils.requireString(request, "realName"),
                ParamUtils.requireString(request, "role"),
                ParamUtils.getString(request, "phone"))));
    }

    private void enable(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("用户已启用",
                userService.enableUser(operator, ParamUtils.requireLong(request, "id"))));
    }

    private void disable(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("用户已停用",
                userService.disableUser(operator, ParamUtils.requireLong(request, "id"))));
    }

    private void resetPassword(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("密码已重置为 " + UserManagementService.DEFAULT_RESET_PASSWORD,
                userService.resetPassword(operator, ParamUtils.requireLong(request, "id"))));
    }

    private String path(HttpServletRequest request) {
        String pathInfo = request.getPathInfo();
        return pathInfo == null ? "" : pathInfo;
    }

    private void handleException(HttpServletResponse response, Exception e) throws IOException {
        if (e instanceof SecurityException) {
            writeError(response, 403, e.getMessage());
        } else if (e instanceof IllegalStateException) {
            writeError(response, 409, e.getMessage());
        } else if (e instanceof IllegalArgumentException) {
            writeError(response, 400, e.getMessage());
        } else {
            writeError(response, 500, "系统内部错误");
        }
    }
}
