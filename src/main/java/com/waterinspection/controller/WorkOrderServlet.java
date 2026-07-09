package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.dto.UserSession;
import com.waterinspection.dto.WorkOrderQuery;
import com.waterinspection.model.RiskWorkOrder;
import com.waterinspection.service.FileStorageService;
import com.waterinspection.service.WorkOrderService;
import com.waterinspection.util.ParamUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/api/work-orders/*")
@MultipartConfig(maxFileSize = 10L * 1024L * 1024L, maxRequestSize = 12L * 1024L * 1024L)
public class WorkOrderServlet extends BaseServlet {
    private final WorkOrderService workOrderService = new WorkOrderService();
    private final FileStorageService fileStorageService = new FileStorageService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            UserSession user = requireCurrentUser(request);
            String path = path(request);
            if ("".equals(path) || "/".equals(path)) {
                list(request, response, user);
                return;
            }
            if ("/detail".equals(path)) {
                detail(request, response, user);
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
            UserSession user = requireCurrentUser(request);
            String path = path(request);
            if ("/manual-create".equals(path)) {
                manualCreate(request, response, user);
                return;
            }
            if ("/create-from-ai".equals(path)) {
                createFromAi(request, response, user);
                return;
            }
            if ("/assign".equals(path)) {
                assign(request, response, user);
                return;
            }
            if ("/handle".equals(path)) {
                handle(request, response, user);
                return;
            }
            if ("/acceptance".equals(path)) {
                acceptance(request, response, user);
                return;
            }
            writeError(response, 404, "接口不存在");
        } catch (Exception e) {
            handleException(response, e);
        }
    }

    private void list(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        WorkOrderQuery query = new WorkOrderQuery();
        query.setOrderNo(ParamUtils.getString(request, "orderNo"));
        query.setRiskType(ParamUtils.getString(request, "riskType"));
        query.setRiskLevel(ParamUtils.getString(request, "riskLevel"));
        query.setSource(ParamUtils.getString(request, "source"));
        query.setStatus(ParamUtils.getString(request, "status"));
        query.setHandlerId(ParamUtils.getLong(request, "handlerId"));
        query.setStartTime(ParamUtils.getString(request, "startTime"));
        query.setEndTime(ParamUtils.getString(request, "endTime"));
        query.setPageNo(ParamUtils.pageNo(request));
        query.setPageSize(ParamUtils.pageSize(request));
        writeJson(response, ApiResponse.success(workOrderService.list(user, query)));
    }

    private void detail(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        Long workOrderId = ParamUtils.getLong(request, "workOrderId");
        if (workOrderId == null) {
            workOrderId = ParamUtils.requireLong(request, "id");
        }
        writeJson(response, ApiResponse.success(workOrderService.detail(user, workOrderId)));
    }

    private void manualCreate(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        RiskWorkOrder order = workOrderService.manualCreate(
                user,
                ParamUtils.requireLong(request, "recordId"),
                ParamUtils.requireString(request, "riskType"),
                ParamUtils.requireString(request, "riskLevel"),
                ParamUtils.requireString(request, "riskDescription"),
                ParamUtils.getString(request, "rectificationSuggestion")
        );
        writeJson(response, ApiResponse.success("手动隐患工单创建成功", order));
    }

    private void createFromAi(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        RiskWorkOrder order = workOrderService.createFromAiReview(
                user,
                ParamUtils.requireLong(request, "aiResultId"),
                ParamUtils.getString(request, "riskType"),
                ParamUtils.requireString(request, "riskLevel"),
                ParamUtils.getString(request, "riskDescription"),
                ParamUtils.getString(request, "rectificationSuggestion"),
                ParamUtils.getString(request, "confirmComment")
        );
        writeJson(response, ApiResponse.success("AI 复核隐患工单创建成功", order));
    }

    private void assign(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        RiskWorkOrder order = workOrderService.assign(
                user,
                ParamUtils.requireLong(request, "workOrderId"),
                ParamUtils.requireLong(request, "handlerId")
        );
        writeJson(response, ApiResponse.success("工单分派成功", order));
    }

    private void handle(HttpServletRequest request, HttpServletResponse response, UserSession user)
            throws IOException, ServletException {
        String handlePhotoPath = fileStorageService.saveWorkOrderPhoto(getServletContext(), request.getPart("handlePhoto"));
        RiskWorkOrder order = workOrderService.handle(
                user,
                ParamUtils.requireLong(request, "workOrderId"),
                ParamUtils.requireString(request, "handleResult"),
                handlePhotoPath
        );
        writeJson(response, ApiResponse.success("整改结果已提交", order));
    }

    private void acceptance(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        RiskWorkOrder order = workOrderService.acceptance(
                user,
                ParamUtils.requireLong(request, "workOrderId"),
                ParamUtils.requireString(request, "result"),
                ParamUtils.getString(request, "comment")
        );
        writeJson(response, ApiResponse.success("验收处理完成", order));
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
