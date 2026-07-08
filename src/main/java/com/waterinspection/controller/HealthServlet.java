package com.waterinspection.controller;

import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.BaseServlet;
import com.waterinspection.db.JdbcUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

@WebServlet("/api/health")
public class HealthServlet extends BaseServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("status", "UP");
        data.put("database", databaseStatus());
        data.put("time", LocalDateTime.now().toString());
        writeJson(response, ApiResponse.success("ok", data));
    }

    private String databaseStatus() {
        try (Connection ignored = JdbcUtils.getConnection()) {
            return "UP";
        } catch (SQLException | RuntimeException e) {
            return "DOWN";
        }
    }
}
