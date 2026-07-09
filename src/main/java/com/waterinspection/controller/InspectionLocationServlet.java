package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.InspectionLocation;
import com.waterinspection.service.InspectionLocationService;
import com.waterinspection.util.ParamUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/api/locations/*")
public class InspectionLocationServlet extends BaseServlet {
    private final InspectionLocationService locationService = new InspectionLocationService();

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
        writeJson(response, ApiResponse.success(locationService.listLocations(operator,
                ParamUtils.getString(request, "keyword"),
                ParamUtils.getString(request, "facilityType"),
                parseEnabled(ParamUtils.getString(request, "enabled")),
                ParamUtils.pageNo(request),
                ParamUtils.pageSize(request))));
    }

    private void detail(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success(locationService.getLocation(operator,
                ParamUtils.requireLong(request, "id"))));
    }

    private void create(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("巡检地点创建成功",
                locationService.createLocation(operator, buildLocation(request, null))));
    }

    private void update(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        InspectionLocation location = buildLocation(request, ParamUtils.requireLong(request, "id"));
        writeJson(response, ApiResponse.success("巡检地点更新成功",
                locationService.updateLocation(operator, location, parseEnabled(ParamUtils.getString(request, "enabled")))));
    }

    private void enable(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("巡检地点已启用",
                locationService.enableLocation(operator, ParamUtils.requireLong(request, "id"))));
    }

    private void disable(HttpServletRequest request, HttpServletResponse response, UserSession operator) throws IOException {
        writeJson(response, ApiResponse.success("巡检地点已停用",
                locationService.disableLocation(operator, ParamUtils.requireLong(request, "id"))));
    }

    private InspectionLocation buildLocation(HttpServletRequest request, Long id) {
        InspectionLocation location = new InspectionLocation();
        location.setId(id);
        location.setLocationCode(ParamUtils.requireString(request, "locationCode"));
        location.setLocationName(ParamUtils.requireString(request, "locationName"));
        location.setFacilityType(ParamUtils.requireString(request, "facilityType"));
        location.setFacilityName(ParamUtils.requireString(request, "facilityName"));
        location.setAdministrativeArea(ParamUtils.getString(request, "administrativeArea"));
        location.setAddress(ParamUtils.requireString(request, "address"));
        location.setLongitude(locationService.parseCoordinate(ParamUtils.getString(request, "longitude"), "longitude"));
        location.setLatitude(locationService.parseCoordinate(ParamUtils.getString(request, "latitude"), "latitude"));
        location.setDescription(ParamUtils.getString(request, "description"));
        return location;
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
