package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.dto.UserSession;
import com.waterinspection.service.DashboardService;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/api/dashboard/*")
public class DashboardServlet extends BaseServlet {
    private final DashboardService dashboardService = new DashboardService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            UserSession user = requireCurrentUser(request);
            String path = path(request);
            if ("/summary".equals(path)) {
                writeJson(response, ApiResponse.success(dashboardService.summary(user)));
                return;
            }
            if ("/todos".equals(path)) {
                writeJson(response, ApiResponse.success(dashboardService.todos(user)));
                return;
            }
            if ("/activities".equals(path)) {
                writeJson(response, ApiResponse.success(dashboardService.activities(user)));
                return;
            }
            writeError(response, 404, "接口不存在");
        } catch (Exception e) {
            handleException(response, e);
        }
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
