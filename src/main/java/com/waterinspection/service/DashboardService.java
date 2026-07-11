package com.waterinspection.service;

import com.waterinspection.dao.DashboardDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.DashboardActivity;
import com.waterinspection.dto.DashboardSummary;
import com.waterinspection.dto.DashboardTodo;
import com.waterinspection.dto.UserSession;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

public class DashboardService {
    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private final DashboardDao dashboardDao = new DashboardDao();

    public DashboardSummary summary(UserSession user) {
        return JdbcUtils.execute(connection -> {
            DashboardSummary summary = dashboardDao.summary(connection, user);
            summary.setCurrentDate(DATE_FORMATTER.format(LocalDate.now()));
            summary.setSystemStatus("运行中");
            return summary;
        });
    }

    public List<DashboardTodo> todos(UserSession user) {
        return JdbcUtils.execute(connection -> dashboardDao.todos(connection, user, 8));
    }

    public List<DashboardActivity> activities(UserSession user) {
        return JdbcUtils.execute(connection -> {
            List<DashboardActivity> activities = new ArrayList<>();
            activities.addAll(dashboardDao.recentRecords(connection, user, 5));
            activities.addAll(dashboardDao.recentAiResults(connection, user, 5));
            activities.addAll(dashboardDao.recentWorkOrderLogs(connection, user, 5));
            activities.sort((left, right) -> safe(right.getTimeText()).compareTo(safe(left.getTimeText())));
            if (activities.size() <= 8) {
                return activities;
            }
            return new ArrayList<>(activities.subList(0, 8));
        });
    }

    private String safe(String value) {
        return value == null ? "" : value;
    }
}
