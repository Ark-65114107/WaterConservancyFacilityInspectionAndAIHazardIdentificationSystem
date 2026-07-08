package com.waterinspection.dao;

import com.waterinspection.dto.RecordQuery;
import com.waterinspection.model.InspectionRecord;
import com.waterinspection.util.ParamUtils;
import com.waterinspection.util.TextUtils;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class InspectionRecordDao extends BaseDao {
    public long insert(Connection connection, InspectionRecord record) {
        String sql = "INSERT INTO inspection_record "
                + "(task_id, inspector_id, content, photo_path, check_in_location, longitude, latitude, remark) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        return insertAndReturnId(
                connection,
                sql,
                record.getTaskId(),
                record.getInspectorId(),
                record.getContent(),
                record.getPhotoPath(),
                record.getCheckInLocation(),
                record.getLongitude(),
                record.getLatitude(),
                record.getRemark()
        );
    }

    public InspectionRecord findById(Connection connection, long id) {
        String sql = baseSelect() + " WHERE r.id = ?";
        return queryOne(connection, sql, this::mapRecord, id);
    }

    public List<InspectionRecord> list(Connection connection, RecordQuery query) {
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder(baseSelect());
        appendWhere(sql, params, query);
        sql.append(" ORDER BY r.created_at DESC LIMIT ? OFFSET ?");
        params.add(query.getPageSize());
        params.add(ParamUtils.offset(query.getPageNo(), query.getPageSize()));
        return query(connection, sql.toString(), this::mapRecord, params.toArray());
    }

    public long countRecords(Connection connection, RecordQuery query) {
        List<Object> params = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT COUNT(1) FROM inspection_record r "
                + "JOIN inspection_task t ON r.task_id = t.id");
        appendWhere(sql, params, query);
        return count(connection, sql.toString(), params.toArray());
    }

    private String baseSelect() {
        return "SELECT r.id, r.task_id, t.task_no, t.facility_name, r.inspector_id, u.real_name AS inspector_name, "
                + "r.content, r.photo_path, r.check_in_location, r.longitude, r.latitude, r.remark, "
                + "r.created_at, r.updated_at "
                + "FROM inspection_record r "
                + "JOIN inspection_task t ON r.task_id = t.id "
                + "LEFT JOIN sys_user u ON r.inspector_id = u.id";
    }

    private void appendWhere(StringBuilder sql, List<Object> params, RecordQuery query) {
        sql.append(" WHERE 1 = 1");
        if (query.getTaskId() != null) {
            sql.append(" AND r.task_id = ?");
            params.add(query.getTaskId());
        }
        if (query.getInspectorId() != null) {
            sql.append(" AND r.inspector_id = ?");
            params.add(query.getInspectorId());
        }
        if (!TextUtils.isBlank(query.getFacilityName())) {
            sql.append(" AND t.facility_name LIKE ?");
            params.add("%" + query.getFacilityName() + "%");
        }
    }

    private InspectionRecord mapRecord(ResultSet resultSet) throws SQLException {
        InspectionRecord record = new InspectionRecord();
        record.setId(resultSet.getLong("id"));
        record.setTaskId(resultSet.getLong("task_id"));
        record.setTaskNo(resultSet.getString("task_no"));
        record.setFacilityName(resultSet.getString("facility_name"));
        record.setInspectorId(resultSet.getLong("inspector_id"));
        record.setInspectorName(resultSet.getString("inspector_name"));
        record.setContent(resultSet.getString("content"));
        record.setPhotoPath(resultSet.getString("photo_path"));
        record.setCheckInLocation(resultSet.getString("check_in_location"));
        record.setLongitude((BigDecimal) resultSet.getObject("longitude"));
        record.setLatitude((BigDecimal) resultSet.getObject("latitude"));
        record.setRemark(resultSet.getString("remark"));
        record.setCreatedAt(toLocalDateTime(resultSet.getTimestamp("created_at")));
        record.setUpdatedAt(toLocalDateTime(resultSet.getTimestamp("updated_at")));
        return record;
    }

    private java.time.LocalDateTime toLocalDateTime(Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toLocalDateTime();
    }
}
