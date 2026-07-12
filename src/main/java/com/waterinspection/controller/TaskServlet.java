package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.dto.TaskQuery;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.InspectionTask;
import com.waterinspection.service.InspectionTaskService;
import com.waterinspection.util.ParamUtils;
import com.waterinspection.util.TimeUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDateTime;

@WebServlet("/api/tasks/*")
public class TaskServlet extends BaseServlet {
    private final InspectionTaskService taskService = new InspectionTaskService();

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
                create(request, response, user);
                return;
            }
            if ("/assign".equals(path)) {
                assign(request, response, user);
                return;
            }
            if ("/update".equals(path)) {
                update(request, response, user);
                return;
            }
            if ("/accept".equals(path)) {
                accept(request, response, user);
                return;
            }
            if ("/check-in".equals(path)) {
                checkIn(request, response, user);
                return;
            }
            if ("/cancel".equals(path)) {
                cancel(request, response, user);
                return;
            }
            writeError(response, 404, "接口不存在");
        } catch (Exception e) {
            handleException(response, e);
        }
    }

    private void create(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        Long locationId = ParamUtils.getLong(request, "locationId");
        String facilityName = locationId == null ? ParamUtils.requireString(request, "facilityName") : ParamUtils.getString(request, "facilityName");
        String facilityType = locationId == null ? ParamUtils.requireString(request, "facilityType") : ParamUtils.getString(request, "facilityType");
        String location = locationId == null ? ParamUtils.requireString(request, "location") : ParamUtils.getString(request, "location");
        String description = ParamUtils.getString(request, "description");
        Long inspectorId = ParamUtils.getLong(request, "inspectorId");
        LocalDateTime deadline = TimeUtils.parseDateTime(ParamUtils.requireString(request, "deadline"));
        InspectionTask task = taskService.createTask(user, locationId, facilityName, facilityType, location, description, inspectorId, deadline);
        writeJson(response, ApiResponse.success("任务创建成功", task));
    }

    private void list(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        TaskQuery query = new TaskQuery();
        query.setTaskNo(ParamUtils.getString(request, "taskNo"));
        query.setFacilityName(ParamUtils.getString(request, "facilityName"));
        query.setFacilityType(ParamUtils.getString(request, "facilityType"));
        query.setStatus(ParamUtils.getString(request, "status"));
        query.setInspectorId(ParamUtils.getLong(request, "inspectorId"));
        query.setPageNo(ParamUtils.pageNo(request));
        query.setPageSize(ParamUtils.pageSize(request));
        writeJson(response, ApiResponse.success(taskService.listTasks(user, query)));
    }

    private void detail(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        long taskId = ParamUtils.requireLong(request, "taskId");
        writeJson(response, ApiResponse.success(taskService.getTask(user, taskId)));
    }

    private void assign(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        long taskId = ParamUtils.requireLong(request, "taskId");
        long inspectorId = ParamUtils.requireLong(request, "inspectorId");
        writeJson(response, ApiResponse.success("任务派发成功", taskService.assignTask(user, taskId, inspectorId)));
    }

    private void update(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        long taskId = ParamUtils.requireLong(request, "taskId");
        Long locationId = ParamUtils.getLong(request, "locationId");
        String facilityName = locationId == null ? ParamUtils.requireString(request, "facilityName") : ParamUtils.getString(request, "facilityName");
        String facilityType = locationId == null ? ParamUtils.requireString(request, "facilityType") : ParamUtils.getString(request, "facilityType");
        String location = locationId == null ? ParamUtils.requireString(request, "location") : ParamUtils.getString(request, "location");
        String description = ParamUtils.getString(request, "description");
        Long inspectorId = ParamUtils.getLong(request, "inspectorId");
        LocalDateTime deadline = TimeUtils.parseDateTime(ParamUtils.requireString(request, "deadline"));
        InspectionTask task = taskService.updateTask(user, taskId, locationId, facilityName, facilityType, location, description, inspectorId, deadline);
        writeJson(response, ApiResponse.success("任务更新成功", task));
    }

    private void accept(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        long taskId = ParamUtils.requireLong(request, "taskId");
        writeJson(response, ApiResponse.success("任务领取成功", taskService.acceptTask(user, taskId)));
    }

    private void checkIn(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        long taskId = ParamUtils.requireLong(request, "taskId");
        String location = ParamUtils.requireString(request, "checkInLocation");
        writeJson(response, ApiResponse.success("巡检打卡成功", taskService.checkIn(user, taskId, location)));
    }

    private void cancel(HttpServletRequest request, HttpServletResponse response, UserSession user) throws IOException {
        long taskId = ParamUtils.requireLong(request, "taskId");
        writeJson(response, ApiResponse.success("任务已取消", taskService.cancelTask(user, taskId)));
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
