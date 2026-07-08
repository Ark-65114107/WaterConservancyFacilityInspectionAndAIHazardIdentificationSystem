package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.dto.UserSession;
import com.waterinspection.service.AiRiskService;
import com.waterinspection.util.ParamUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/api/ai-risk/*")
public class AiRiskServlet extends BaseServlet {
    private final AiRiskService aiRiskService = new AiRiskService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            UserSession user = requireCurrentUser(request);
            if ("/result".equals(path(request))) {
                long recordId = ParamUtils.requireLong(request, "recordId");
                writeJson(response, ApiResponse.success(aiRiskService.findByRecord(user, recordId)));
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
            if ("/recognize".equals(path)) {
                long recordId = ParamUtils.requireLong(request, "recordId");
                boolean force = "true".equalsIgnoreCase(ParamUtils.getString(request, "force"));
                writeJson(response, ApiResponse.success("AI 识别完成", aiRiskService.recognize(
                        user,
                        recordId,
                        force,
                        getServletContext()
                )));
                return;
            }
            if ("/review".equals(path)) {
                long aiResultId = ParamUtils.requireLong(request, "aiResultId");
                String reviewResult = ParamUtils.requireString(request, "reviewResult");
                String riskType = ParamUtils.getString(request, "riskType");
                String riskLevel = ParamUtils.getString(request, "riskLevel");
                String reviewComment = ParamUtils.getString(request, "reviewComment");
                boolean createWorkOrder = "true".equalsIgnoreCase(ParamUtils.getString(request, "createWorkOrder"));
                writeJson(response, ApiResponse.success("AI 识别结果复核完成", aiRiskService.review(
                        user,
                        aiResultId,
                        reviewResult,
                        riskType,
                        riskLevel,
                        reviewComment,
                        createWorkOrder
                )));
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
        } else if (e instanceof IllegalArgumentException) {
            writeError(response, 400, e.getMessage());
        } else if (e instanceof IllegalStateException) {
            writeError(response, 409, e.getMessage());
        } else {
            writeError(response, 500, "系统内部错误");
        }
    }
}
