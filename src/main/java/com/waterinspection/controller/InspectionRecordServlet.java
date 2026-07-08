package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.dto.RecordQuery;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.InspectionRecord;
import com.waterinspection.service.AiRiskService;
import com.waterinspection.service.FileStorageService;
import com.waterinspection.service.InspectionRecordService;
import com.waterinspection.util.ParamUtils;
import com.waterinspection.util.TextUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;

@WebServlet("/api/records/*")
@MultipartConfig(maxFileSize = 10L * 1024L * 1024L, maxRequestSize = 12L * 1024L * 1024L)
public class InspectionRecordServlet extends BaseServlet {
    private final InspectionRecordService recordService = new InspectionRecordService();
    private final AiRiskService aiRiskService = new AiRiskService();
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
            if ("".equals(path) || "/".equals(path)) {
                submit(request, response, user);
                return;
            }
            writeError(response, 404, "接口不存在");
        } catch (Exception e) {
            handleException(response, e);
        }
    }

    private void submit(HttpServletRequest request, HttpServletResponse response, UserSession user)
            throws IOException, ServletException {
        long taskId = ParamUtils.requireLong(request, "taskId");
        String content = ParamUtils.requireString(request, "content");
        String photoPath = fileStorageService.saveInspectionPhoto(getServletContext(), request.getPart("photo"));
        InspectionRecord record = recordService.submitRecord(
                user,
                taskId,
                content,
                photoPath,
                ParamUtils.getString(request, "checkInLocation"),
                decimal(request, "longitude"),
                decimal(request, "latitude"),
                ParamUtils.getString(request, "remark")
        );
        aiRiskService.recognize(user, record.getId(), false, getServletContext());
        writeJson(response, ApiResponse.success("巡检记录提交成功", record));
    }

    private void list(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        RecordQuery query = new RecordQuery();
        query.setTaskId(ParamUtils.getLong(request, "taskId"));
        query.setInspectorId(ParamUtils.getLong(request, "inspectorId"));
        query.setFacilityName(ParamUtils.getString(request, "facilityName"));
        query.setPageNo(ParamUtils.pageNo(request));
        query.setPageSize(ParamUtils.pageSize(request));
        writeJson(response, ApiResponse.success(recordService.listRecords(user, query)));
    }

    private void detail(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        long recordId = ParamUtils.requireLong(request, "recordId");
        writeJson(response, ApiResponse.success(recordService.getRecord(user, recordId)));
    }

    private BigDecimal decimal(HttpServletRequest request, String name) {
        String value = ParamUtils.getString(request, name);
        if (TextUtils.isBlank(value)) {
            return null;
        }
        try {
            return new BigDecimal(value);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(name + " must be a decimal");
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
