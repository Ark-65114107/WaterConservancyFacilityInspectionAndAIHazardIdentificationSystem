package com.waterinspection.service;

import com.waterinspection.common.PageResult;
import com.waterinspection.dao.InspectionLocationDao;
import com.waterinspection.dao.InspectionTaskDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.TaskQuery;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.InspectionLocation;
import com.waterinspection.model.InspectionTask;
import com.waterinspection.util.TaskNoGenerator;

import java.time.LocalDateTime;
import java.util.List;

public class InspectionTaskService {
    private final InspectionTaskDao taskDao = new InspectionTaskDao();
    private final InspectionLocationDao locationDao = new InspectionLocationDao();

    public InspectionTask createTask(
            UserSession operator,
            Long locationId,
            String facilityName,
            String facilityType,
            String location,
            String description,
            Long inspectorId,
            LocalDateTime deadline
    ) {
        requireAdmin(operator);
        if (deadline == null) {
            throw new IllegalArgumentException("deadline cannot be empty");
        }
        InspectionTask task = new InspectionTask();
        task.setTaskNo(TaskNoGenerator.generate());
        task.setLocationId(locationId);
        task.setFacilityName(facilityName);
        task.setFacilityType(facilityType);
        task.setLocation(location);
        task.setDescription(description);
        task.setCreatorId(operator.getUserId());
        task.setInspectorId(inspectorId);
        task.setStatus(inspectorId == null ? "PENDING_ASSIGN" : "PENDING_ACCEPT");
        task.setDeadline(deadline);

        long id = JdbcUtils.transaction(connection -> {
            if (locationId != null) {
                InspectionLocation selectedLocation = locationDao.findById(connection, locationId);
                if (selectedLocation == null || !Boolean.TRUE.equals(selectedLocation.getEnabled())) {
                    throw new IllegalArgumentException("巡检地点不存在或已停用");
                }
                task.setFacilityName(selectedLocation.getFacilityName());
                task.setFacilityType(selectedLocation.getFacilityType());
                task.setLocation(selectedLocation.getAddress());
            }
            return taskDao.insert(connection, task);
        });
        return getTask(operator, id);
    }

    public PageResult<InspectionTask> listTasks(UserSession operator, TaskQuery query) {
        requireAdminOrInspector(operator);
        if (!"ADMIN".equals(operator.getRole())) {
            query.setInspectorId(operator.getUserId());
        }
        return JdbcUtils.execute(connection -> {
            long total = taskDao.countTasks(connection, query);
            List<InspectionTask> records = taskDao.list(connection, query);
            return new PageResult<>(total, query.getPageNo(), query.getPageSize(), records);
        });
    }

    public InspectionTask getTask(UserSession operator, long taskId) {
        requireAdminOrInspector(operator);
        InspectionTask task = JdbcUtils.execute(connection -> taskDao.findById(connection, taskId));
        if (task == null) {
            throw new IllegalArgumentException("任务不存在");
        }
        if (!"ADMIN".equals(operator.getRole()) && !operator.getUserId().equals(task.getInspectorId())) {
            throw new SecurityException("当前用户无权限查看该任务");
        }
        return task;
    }

    public InspectionTask assignTask(UserSession operator, long taskId, long inspectorId) {
        requireAdmin(operator);
        int updated = JdbcUtils.transaction(connection -> taskDao.assign(connection, taskId, inspectorId));
        if (updated == 0) {
            throw new IllegalStateException("当前任务状态不允许派发");
        }
        return getTask(operator, taskId);
    }

    public InspectionTask acceptTask(UserSession operator, long taskId) {
        requireInspector(operator);
        int updated = JdbcUtils.transaction(connection -> taskDao.accept(connection, taskId, operator.getUserId()));
        if (updated == 0) {
            throw new IllegalStateException("当前任务状态不允许领取");
        }
        return getTask(operator, taskId);
    }

    public InspectionTask checkIn(UserSession operator, long taskId, String location) {
        requireInspector(operator);
        int updated = JdbcUtils.transaction(connection -> taskDao.checkIn(connection, taskId, operator.getUserId(), location));
        if (updated == 0) {
            throw new IllegalStateException("当前任务状态不允许打卡");
        }
        return getTask(operator, taskId);
    }

    public InspectionTask cancelTask(UserSession operator, long taskId) {
        requireAdmin(operator);
        int updated = JdbcUtils.transaction(connection -> taskDao.cancel(connection, taskId));
        if (updated == 0) {
            throw new IllegalStateException("当前任务状态不允许取消");
        }
        return getTask(operator, taskId);
    }

    private void requireAdmin(UserSession operator) {
        if (!"ADMIN".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权限执行该操作");
        }
    }

    private void requireInspector(UserSession operator) {
        if (!"INSPECTOR".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权限执行该操作");
        }
    }

    private void requireAdminOrInspector(UserSession operator) {
        if (!"ADMIN".equals(operator.getRole()) && !"INSPECTOR".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权限执行该操作");
        }
    }
}
