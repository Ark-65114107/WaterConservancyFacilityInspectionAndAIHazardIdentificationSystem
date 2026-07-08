package com.waterinspection.dao;

import com.waterinspection.model.WorkOrderLog;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;

public class WorkOrderLogDao extends BaseDao {
    public long insert(Connection connection, WorkOrderLog log) {
        String sql = "INSERT INTO work_order_log "
                + "(work_order_id, operator_id, action, from_status, to_status, comment) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        return insertAndReturnId(
                connection,
                sql,
                log.getWorkOrderId(),
                log.getOperatorId(),
                log.getAction(),
                log.getFromStatus(),
                log.getToStatus(),
                log.getComment()
        );
    }

    public List<WorkOrderLog> findByWorkOrderId(Connection connection, long workOrderId) {
        String sql = "SELECT l.id, l.work_order_id, l.operator_id, u.real_name AS operator_name, "
                + "l.action, l.from_status, l.to_status, l.comment, l.created_at "
                + "FROM work_order_log l "
                + "JOIN sys_user u ON l.operator_id = u.id "
                + "WHERE l.work_order_id = ? ORDER BY l.created_at ASC, l.id ASC";
        return query(connection, sql, this::mapLog, workOrderId);
    }

    private WorkOrderLog mapLog(ResultSet resultSet) throws SQLException {
        WorkOrderLog log = new WorkOrderLog();
        log.setId(resultSet.getLong("id"));
        log.setWorkOrderId(resultSet.getLong("work_order_id"));
        log.setOperatorId(resultSet.getLong("operator_id"));
        log.setOperatorName(resultSet.getString("operator_name"));
        log.setAction(resultSet.getString("action"));
        log.setFromStatus(resultSet.getString("from_status"));
        log.setToStatus(resultSet.getString("to_status"));
        log.setComment(resultSet.getString("comment"));
        log.setCreatedAt(toLocalDateTime(resultSet.getTimestamp("created_at")));
        return log;
    }

    private java.time.LocalDateTime toLocalDateTime(Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toLocalDateTime();
    }
}
