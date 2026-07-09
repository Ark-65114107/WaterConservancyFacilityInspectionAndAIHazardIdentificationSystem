package com.waterinspection.dao;

import com.waterinspection.dto.WorkOrderQuery;
import com.waterinspection.model.RiskWorkOrder;
import com.waterinspection.util.ParamUtils;
import com.waterinspection.util.TextUtils;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class RiskWorkOrderDao extends BaseDao {
    public long insert(Connection connection, RiskWorkOrder order) {
        String sql = "INSERT INTO risk_work_order "
                + "(order_no, task_id, record_id, ai_result_id, source, risk_type, risk_level, "
                + "risk_description, rectification_suggestion, manual_creator_id, confirm_status, "
                + "confirm_user_id, confirm_comment, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        return insertAndReturnId(
                connection,
                sql,
                order.getOrderNo(),
                order.getTaskId(),
                order.getRecordId(),
                order.getAiResultId(),
                order.getSource(),
                order.getRiskType(),
                order.getRiskLevel(),
                order.getRiskDescription(),
                order.getRectificationSuggestion(),
                order.getManualCreatorId(),
                order.getConfirmStatus(),
                order.getConfirmUserId(),
                order.getConfirmComment(),
                order.getStatus()
        );
    }

    public RiskWorkOrder findById(Connection connection, long id) {
        return queryOne(connection, baseSelect() + " WHERE wo.id = ?", this::mapOrder, id);
    }

    public List<RiskWorkOrder> list(Connection connection, WorkOrderQuery query) {
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder(baseSelect());
        appendWhere(sql, params, query);
        sql.append(" ORDER BY wo.created_at DESC LIMIT ? OFFSET ?");
        params.add(query.getPageSize());
        params.add(ParamUtils.offset(query.getPageNo(), query.getPageSize()));
        return query(connection, sql.toString(), this::mapOrder, params.toArray());
    }

    public long countOrders(Connection connection, WorkOrderQuery query) {
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT COUNT(1) FROM risk_work_order wo");
        appendWhere(sql, params, query);
        return count(connection, sql.toString(), params.toArray());
    }

    public boolean existsOpenByRecordAndRisk(Connection connection, long recordId, String riskType) {
        String sql = "SELECT COUNT(1) FROM risk_work_order "
                + "WHERE record_id = ? AND risk_type = ? AND status <> 'CLOSED'";
        return count(connection, sql, recordId, riskType) > 0;
    }

    public boolean existsByAiResultId(Connection connection, long aiResultId) {
        String sql = "SELECT COUNT(1) FROM risk_work_order WHERE ai_result_id = ?";
        return count(connection, sql, aiResultId) > 0;
    }

    public int assign(Connection connection, long id, long handlerId) {
        String sql = "UPDATE risk_work_order SET handler_id = ?, status = 'PROCESSING' "
                + "WHERE id = ? AND status = 'PENDING_ASSIGN'";
        return update(connection, sql, handlerId, id);
    }

    public int handle(Connection connection, long id, String handleResult, String handlePhotoPath) {
        String sql = "UPDATE risk_work_order SET handle_result = ?, handle_photo_path = ?, "
                + "status = 'PENDING_ACCEPTANCE' WHERE id = ? AND status = 'PROCESSING'";
        return update(connection, sql, handleResult, handlePhotoPath, id);
    }

    public int close(Connection connection, long id, String acceptanceResult) {
        String sql = "UPDATE risk_work_order SET status = 'CLOSED', acceptance_result = ?, closed_at = NOW() "
                + "WHERE id = ? AND status = 'PENDING_ACCEPTANCE'";
        return update(connection, sql, acceptanceResult, id);
    }

    public int rejectAcceptance(Connection connection, long id, String acceptanceResult) {
        String sql = "UPDATE risk_work_order SET status = 'PROCESSING', acceptance_result = ? "
                + "WHERE id = ? AND status = 'PENDING_ACCEPTANCE'";
        return update(connection, sql, acceptanceResult, id);
    }

    private String baseSelect() {
        return "SELECT wo.id, wo.order_no, wo.task_id, t.task_no, t.facility_name, "
                + "wo.record_id, wo.ai_result_id, wo.source, wo.risk_type, wo.risk_level, "
                + "wo.risk_description, wo.rectification_suggestion, wo.manual_creator_id, "
                + "mc.real_name AS manual_creator_name, wo.confirm_status, wo.confirm_user_id, "
                + "cu.real_name AS confirm_user_name, wo.confirm_comment, wo.handler_id, "
                + "hu.real_name AS handler_name, wo.status, wo.handle_result, wo.handle_photo_path, "
                + "wo.acceptance_result, "
                + "r.photo_path AS record_photo_path, wo.created_at, wo.updated_at, wo.closed_at "
                + "FROM risk_work_order wo "
                + "JOIN inspection_task t ON wo.task_id = t.id "
                + "JOIN inspection_record r ON wo.record_id = r.id "
                + "LEFT JOIN sys_user mc ON wo.manual_creator_id = mc.id "
                + "LEFT JOIN sys_user cu ON wo.confirm_user_id = cu.id "
                + "LEFT JOIN sys_user hu ON wo.handler_id = hu.id";
    }

    private void appendWhere(StringBuilder sql, List<Object> params, WorkOrderQuery query) {
        sql.append(" WHERE 1 = 1");
        if (!TextUtils.isBlank(query.getOrderNo())) {
            sql.append(" AND wo.order_no LIKE ?");
            params.add("%" + query.getOrderNo() + "%");
        }
        if (!TextUtils.isBlank(query.getRiskType())) {
            sql.append(" AND wo.risk_type = ?");
            params.add(query.getRiskType());
        }
        if (!TextUtils.isBlank(query.getRiskLevel())) {
            sql.append(" AND wo.risk_level = ?");
            params.add(query.getRiskLevel());
        }
        if (!TextUtils.isBlank(query.getSource())) {
            sql.append(" AND wo.source = ?");
            params.add(query.getSource());
        }
        if (!TextUtils.isBlank(query.getStatus())) {
            sql.append(" AND wo.status = ?");
            params.add(query.getStatus());
        }
        if (query.getHandlerId() != null) {
            sql.append(" AND wo.handler_id = ?");
            params.add(query.getHandlerId());
        }
        if (!TextUtils.isBlank(query.getStartTime())) {
            sql.append(" AND wo.created_at >= ?");
            params.add(query.getStartTime());
        }
        if (!TextUtils.isBlank(query.getEndTime())) {
            sql.append(" AND wo.created_at <= ?");
            params.add(query.getEndTime());
        }
    }

    private RiskWorkOrder mapOrder(ResultSet resultSet) throws SQLException {
        RiskWorkOrder order = new RiskWorkOrder();
        order.setId(resultSet.getLong("id"));
        order.setOrderNo(resultSet.getString("order_no"));
        order.setTaskId(resultSet.getLong("task_id"));
        order.setTaskNo(resultSet.getString("task_no"));
        order.setFacilityName(resultSet.getString("facility_name"));
        order.setRecordId(resultSet.getLong("record_id"));
        long aiResultId = resultSet.getLong("ai_result_id");
        order.setAiResultId(resultSet.wasNull() ? null : aiResultId);
        order.setSource(resultSet.getString("source"));
        order.setRiskType(resultSet.getString("risk_type"));
        order.setRiskLevel(resultSet.getString("risk_level"));
        order.setRiskDescription(resultSet.getString("risk_description"));
        order.setRectificationSuggestion(resultSet.getString("rectification_suggestion"));
        long manualCreatorId = resultSet.getLong("manual_creator_id");
        order.setManualCreatorId(resultSet.wasNull() ? null : manualCreatorId);
        order.setManualCreatorName(resultSet.getString("manual_creator_name"));
        order.setConfirmStatus(resultSet.getString("confirm_status"));
        long confirmUserId = resultSet.getLong("confirm_user_id");
        order.setConfirmUserId(resultSet.wasNull() ? null : confirmUserId);
        order.setConfirmUserName(resultSet.getString("confirm_user_name"));
        order.setConfirmComment(resultSet.getString("confirm_comment"));
        long handlerId = resultSet.getLong("handler_id");
        order.setHandlerId(resultSet.wasNull() ? null : handlerId);
        order.setHandlerName(resultSet.getString("handler_name"));
        order.setStatus(resultSet.getString("status"));
        order.setHandleResult(resultSet.getString("handle_result"));
        order.setHandlePhotoPath(resultSet.getString("handle_photo_path"));
        order.setAcceptanceResult(resultSet.getString("acceptance_result"));
        order.setRecordPhotoPath(resultSet.getString("record_photo_path"));
        order.setCreatedAt(toLocalDateTime(resultSet.getTimestamp("created_at")));
        order.setUpdatedAt(toLocalDateTime(resultSet.getTimestamp("updated_at")));
        order.setClosedAt(toLocalDateTime(resultSet.getTimestamp("closed_at")));
        return order;
    }

    private java.time.LocalDateTime toLocalDateTime(Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toLocalDateTime();
    }
}
