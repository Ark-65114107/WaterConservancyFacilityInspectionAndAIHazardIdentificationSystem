package com.waterinspection.dao;

import com.waterinspection.dto.TaskQuery;
import com.waterinspection.model.InspectionTask;
import com.waterinspection.util.ParamUtils;
import com.waterinspection.util.TextUtils;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class InspectionTaskDao extends BaseDao {
    public long insert(Connection connection, InspectionTask task) {
        String sql = "INSERT INTO inspection_task "
                + "(task_no, location_id, facility_name, facility_type, location, description, creator_id, inspector_id, status, deadline) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        return insertAndReturnId(
                connection,
                sql,
                task.getTaskNo(),
                task.getLocationId(),
                task.getFacilityName(),
                task.getFacilityType(),
                task.getLocation(),
                task.getDescription(),
                task.getCreatorId(),
                task.getInspectorId(),
                task.getStatus(),
                Timestamp.valueOf(task.getDeadline())
        );
    }

    public InspectionTask findById(Connection connection, long id) {
        String sql = baseSelect() + " WHERE t.id = ?";
        return queryOne(connection, sql, this::mapTask, id);
    }

    public List<InspectionTask> list(Connection connection, TaskQuery query) {
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder(baseSelect());
        appendWhere(sql, params, query);
        sql.append(" ORDER BY t.created_at DESC LIMIT ? OFFSET ?");
        params.add(query.getPageSize());
        params.add(ParamUtils.offset(query.getPageNo(), query.getPageSize()));
        return query(connection, sql.toString(), this::mapTask, params.toArray());
    }

    public long countTasks(Connection connection, TaskQuery query) {
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT COUNT(1) FROM inspection_task t");
        appendWhere(sql, params, query);
        return count(connection, sql.toString(), params.toArray());
    }

    public int assign(Connection connection, long taskId, long inspectorId) {
        String sql = "UPDATE inspection_task SET inspector_id = ?, status = 'PENDING_ACCEPT' "
                + "WHERE id = ? AND status IN ('PENDING_ASSIGN', 'PENDING_ACCEPT')";
        return update(connection, sql, inspectorId, taskId);
    }

    public int updateEditableInfo(Connection connection, InspectionTask task) {
        String sql = "UPDATE inspection_task SET location_id = ?, facility_name = ?, facility_type = ?, location = ?, "
                + "description = ?, inspector_id = ?, deadline = ? "
                + "WHERE id = ? AND status IN ('PENDING_ASSIGN', 'PENDING_ACCEPT')";
        return update(
                connection,
                sql,
                task.getLocationId(),
                task.getFacilityName(),
                task.getFacilityType(),
                task.getLocation(),
                task.getDescription(),
                task.getInspectorId(),
                Timestamp.valueOf(task.getDeadline()),
                task.getId()
        );
    }

    public int accept(Connection connection, long taskId, long inspectorId) {
        String sql = "UPDATE inspection_task SET status = 'IN_PROGRESS' "
                + "WHERE id = ? AND inspector_id = ? AND status = 'PENDING_ACCEPT'";
        return update(connection, sql, taskId, inspectorId);
    }

    public int checkIn(Connection connection, long taskId, long inspectorId, String location) {
        String sql = "UPDATE inspection_task SET status = 'CHECKED_IN', check_in_location = ?, check_in_time = NOW() "
                + "WHERE id = ? AND inspector_id = ? AND status = 'IN_PROGRESS'";
        return update(connection, sql, location, taskId, inspectorId);
    }

    public int cancel(Connection connection, long taskId) {
        String sql = "UPDATE inspection_task SET status = 'CANCELLED' "
                + "WHERE id = ? AND status NOT IN ('COMPLETED', 'CANCELLED')";
        return update(connection, sql, taskId);
    }

    public int completeAfterRecord(Connection connection, long taskId, long inspectorId) {
        String sql = "UPDATE inspection_task SET status = 'COMPLETED' "
                + "WHERE id = ? AND inspector_id = ? AND status = 'CHECKED_IN'";
        return update(connection, sql, taskId, inspectorId);
    }

    private String baseSelect() {
        return "SELECT t.id, t.task_no, t.location_id, t.facility_name, t.facility_type, t.location, t.description, "
                + "t.creator_id, t.inspector_id, u.real_name AS inspector_name, t.status, t.deadline, "
                + "t.check_in_time, t.check_in_location, t.created_at, t.updated_at "
                + "FROM inspection_task t LEFT JOIN sys_user u ON t.inspector_id = u.id";
    }

    private void appendWhere(StringBuilder sql, List<Object> params, TaskQuery query) {
        sql.append(" WHERE 1 = 1");
        if (!TextUtils.isBlank(query.getTaskNo())) {
            sql.append(" AND t.task_no = ?");
            params.add(query.getTaskNo());
        }
        if (!TextUtils.isBlank(query.getFacilityName())) {
            sql.append(" AND t.facility_name LIKE ?");
            params.add("%" + query.getFacilityName() + "%");
        }
        if (!TextUtils.isBlank(query.getFacilityType())) {
            sql.append(" AND t.facility_type = ?");
            params.add(query.getFacilityType());
        }
        if (!TextUtils.isBlank(query.getStatus())) {
            sql.append(" AND t.status = ?");
            params.add(query.getStatus());
        }
        if (query.getInspectorId() != null) {
            sql.append(" AND t.inspector_id = ?");
            params.add(query.getInspectorId());
        }
    }

    private InspectionTask mapTask(ResultSet resultSet) throws SQLException {
        InspectionTask task = new InspectionTask();
        task.setId(resultSet.getLong("id"));
        task.setTaskNo(resultSet.getString("task_no"));
        long locationId = resultSet.getLong("location_id");
        task.setLocationId(resultSet.wasNull() ? null : locationId);
        task.setFacilityName(resultSet.getString("facility_name"));
        task.setFacilityType(resultSet.getString("facility_type"));
        task.setLocation(resultSet.getString("location"));
        task.setDescription(resultSet.getString("description"));
        task.setCreatorId(resultSet.getLong("creator_id"));
        long inspectorId = resultSet.getLong("inspector_id");
        task.setInspectorId(resultSet.wasNull() ? null : inspectorId);
        task.setInspectorName(resultSet.getString("inspector_name"));
        task.setStatus(resultSet.getString("status"));
        task.setDeadline(toLocalDateTime(resultSet.getTimestamp("deadline")));
        task.setCheckInTime(toLocalDateTime(resultSet.getTimestamp("check_in_time")));
        task.setCheckInLocation(resultSet.getString("check_in_location"));
        task.setCreatedAt(toLocalDateTime(resultSet.getTimestamp("created_at")));
        task.setUpdatedAt(toLocalDateTime(resultSet.getTimestamp("updated_at")));
        return task;
    }

    private java.time.LocalDateTime toLocalDateTime(Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toLocalDateTime();
    }
}
