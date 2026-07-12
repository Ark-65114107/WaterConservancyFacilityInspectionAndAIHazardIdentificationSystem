package com.waterinspection.service;

import com.waterinspection.common.PageResult;
import com.waterinspection.dao.InspectionLocationDao;
import com.waterinspection.dao.InspectionTaskDao;
import com.waterinspection.dao.UserDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.TaskQuery;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.InspectionLocation;
import com.waterinspection.model.InspectionTask;
import com.waterinspection.model.User;
import com.waterinspection.util.TaskNoGenerator;

import java.time.LocalDateTime;
import java.util.List;

public class InspectionTaskService {
    private final InspectionTaskDao taskDao = new InspectionTaskDao();
    private final InspectionLocationDao locationDao = new InspectionLocationDao();
    private final UserDao userDao = new UserDao();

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
        int updated = JdbcUtils.transaction(connection -> {
            validateEnabledInspector(connection, inspectorId);
            return taskDao.assign(connection, taskId, inspectorId);
        });
        if (updated == 0) {
            throw new IllegalStateException("当前任务状态不允许派发");
        }
        return getTask(operator, taskId);
    }

    public InspectionTask updateTask(
            UserSession operator,
            long taskId,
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
        JdbcUtils.transaction(connection -> {
            InspectionTask existing = taskDao.findById(connection, taskId);
            if (existing == null) {
                throw new IllegalArgumentException("任务不存在");
            }
            if (!"PENDING_ASSIGN".equals(existing.getStatus()) && !"PENDING_ACCEPT".equals(existing.getStatus())) {
                throw new IllegalStateException("当前任务状态不允许编辑");
            }
            if (inspectorId != null && !inspectorId.equals(existing.getInspectorId())) {
                validateEnabledInspector(connection, inspectorId);
            }

            InspectionTask task = new InspectionTask();
            task.setId(taskId);
            task.setLocationId(locationId);
            task.setFacilityName(facilityName);
            task.setFacilityType(facilityType);
            task.setLocation(location);
            task.setDescription(description);
            task.setInspectorId(inspectorId);
            task.setDeadline(deadline);

            if (locationId != null) {
                InspectionLocation selectedLocation = locationDao.findById(connection, locationId);
                if (selectedLocation == null) {
                    throw new IllegalArgumentException("巡检地点不存在");
                }
                if (Boolean.TRUE.equals(selectedLocation.getEnabled())) {
                    task.setFacilityName(selectedLocation.getFacilityName());
                    task.setFacilityType(selectedLocation.getFacilityType());
                    task.setLocation(selectedLocation.getAddress());
                } else {
                    task.setFacilityName(isBlank(facilityName) ? existing.getFacilityName() : facilityName);
                    task.setFacilityType(isBlank(facilityType) ? existing.getFacilityType() : facilityType);
                    task.setLocation(isBlank(location) ? existing.getLocation() : location);
                }
            } else {
                task.setFacilityName(requireValue(facilityName, "facilityName cannot be empty"));
                task.setFacilityType(requireValue(facilityType, "facilityType cannot be empty"));
                task.setLocation(requireValue(location, "location cannot be empty"));
            }

            int updated = taskDao.updateEditableInfo(connection, task);
            if (updated == 0) {
                throw new IllegalStateException("当前任务状态不允许编辑");
            }
            return null;
        });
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

    private void validateEnabledInspector(java.sql.Connection connection, long inspectorId) {
        User inspector = userDao.findById(connection, inspectorId);
        if (inspector == null || !"INSPECTOR".equals(inspector.getRole()) || !"ENABLED".equals(inspector.getStatus())) {
            throw new IllegalArgumentException("巡检人员不存在或不可用");
        }
    }

    private String requireValue(String value, String message) {
        if (isBlank(value)) {
            throw new IllegalArgumentException(message);
        }
        return value.trim();
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
