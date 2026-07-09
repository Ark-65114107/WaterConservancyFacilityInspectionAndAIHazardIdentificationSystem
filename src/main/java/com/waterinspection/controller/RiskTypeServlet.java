package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.dto.UserSession;
import com.waterinspection.service.RiskTypeService;
import com.waterinspection.util.ParamUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/api/risk-types/*")
public class RiskTypeServlet extends BaseServlet {
    private final RiskTypeService riskTypeService = new RiskTypeService();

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
            writeError(response, 404, "接口不存在");
        } catch (Exception e) {
            handleException(response, e);
        }
    }

    private void list(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success(riskTypeService.listRiskTypes(operator,
                ParamUtils.getString(request, "keyword"),
                parseEnabled(ParamUtils.getString(request, "enabled")) ,
                ParamUtils.pageNo(request),
                ParamUtils.pageSize(request))));
    }

    private void detail(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success(riskTypeService.getRiskType(operator,
                ParamUtils.requireString(request, "typeCode"))));
    }

    private void create(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("隐患类型创建成功", riskTypeService.createRiskType(operator,
                ParamUtils.requireString(request, "typeCode"),
                ParamUtils.requireString(request, "typeName"),
                ParamUtils.getString(request, "description"),
                ParamUtils.getInt(request, "sortOrder", 0))));
    }

    private void update(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("隐患类型更新成功", riskTypeService.updateRiskType(operator,
                ParamUtils.requireString(request, "typeCode"),
                ParamUtils.requireString(request, "typeName"),
                ParamUtils.getString(request, "description"),
                ParamUtils.getInt(request, "sortOrder", 0),
                parseEnabled(ParamUtils.getString(request, "enabled")))));
    }

    private void enable(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("隐患类型已启用", riskTypeService.enableRiskType(operator,
                ParamUtils.requireString(request, "typeCode"))));
    }

    private void disable(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("隐患类型已停用", riskTypeService.disableRiskType(operator,
                ParamUtils.requireString(request, "typeCode"))));
    }

    private Boolean parseEnabled(String enabled) {
        if (enabled == null || enabled.isBlank()) {
            return null;
        }
        if ("1".equals(enabled) || "true".equalsIgnoreCase(enabled) || "ENABLED".equalsIgnoreCase(enabled)) {
            return true;
        }
        if ("0".equals(enabled) || "false".equalsIgnoreCase(enabled) || "DISABLED".equalsIgnoreCase(enabled)) {
            return false;
        }
        throw new IllegalArgumentException("enabled is invalid");
    }

    private String path(HttpServletRequest request) {
        String pathInfo = request.getPathInfo();
        return pathInfo == null ? "" : pathInfo;
    }

    private void handleException(HttpServletResponse response, Exception e) throws IOException {
        if (e instanceof SecurityException) {
            writeError(response, 403, e.getMessage());
        } else if (e instanceof IllegalStateException) {
            writeError(response, 401, e.getMessage());
        } else if (e instanceof IllegalArgumentException) {
            writeError(response, 400, e.getMessage());
        } else {
            writeError(response, 500, "系统内部错误");
        }
    }
}
