package com.waterinspection.dao;

import com.waterinspection.model.RiskType;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class RiskTypeDao extends BaseDao {
    public RiskType findByCode(Connection connection, String typeCode) {
        String sql = "SELECT type_code, type_name, description, sort_order, enabled, created_at "
                + "FROM risk_type_dict WHERE type_code = ?";
        return queryOne(connection, sql, this::mapRiskType, typeCode);
    }

    public List<RiskType> list(Connection connection, String keyword, Boolean enabled, int offset, int pageSize) {
        StringBuilder sql = new StringBuilder("SELECT type_code, type_name, description, sort_order, enabled, created_at FROM risk_type_dict WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, enabled);
        sql.append(" ORDER BY sort_order ASC, type_code ASC LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add(offset);
        return query(connection, sql.toString(), this::mapRiskType, params.toArray());
    }

    public long count(Connection connection, String keyword, Boolean enabled) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM risk_type_dict WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, enabled);
        return count(connection, sql.toString(), params.toArray());
    }

    public boolean existsCode(Connection connection, String typeCode) {
        String sql = "SELECT COUNT(*) FROM risk_type_dict WHERE type_code = ?";
        return count(connection, sql, typeCode) > 0;
    }

    public int create(Connection connection, RiskType riskType) {
        String sql = "INSERT INTO risk_type_dict (type_code, type_name, description, sort_order, enabled) VALUES (?, ?, ?, ?, ?)";
        return update(connection, sql, riskType.getTypeCode(), riskType.getTypeName(),
                riskType.getDescription(), riskType.getSortOrder(), riskType.getEnabled() ? 1 : 0);
    }

    public int updateInfo(Connection connection, RiskType riskType) {
        String sql = "UPDATE risk_type_dict SET type_name = ?, description = ?, sort_order = ? WHERE type_code = ?";
        return update(connection, sql, riskType.getTypeName(), riskType.getDescription(),
                riskType.getSortOrder(), riskType.getTypeCode());
    }

    public int updateEnabled(Connection connection, String typeCode, boolean enabled) {
        String sql = "UPDATE risk_type_dict SET enabled = ? WHERE type_code = ?";
        return update(connection, sql, enabled ? 1 : 0, typeCode);
    }

    private void appendFilters(StringBuilder sql, List<Object> params, String keyword, Boolean enabled) {
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (type_code LIKE ? OR type_name LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
        }
        if (enabled != null) {
            sql.append(" AND enabled = ?");
            params.add(enabled ? 1 : 0);
        }
    }

    private RiskType mapRiskType(ResultSet resultSet) throws SQLException {
        RiskType riskType = new RiskType();
        riskType.setTypeCode(resultSet.getString("type_code"));
        riskType.setTypeName(resultSet.getString("type_name"));
        riskType.setDescription(resultSet.getString("description"));
        riskType.setSortOrder(resultSet.getInt("sort_order"));
        riskType.setEnabled(resultSet.getInt("enabled") == 1);
        Timestamp createdAt = resultSet.getTimestamp("created_at");
        riskType.setCreatedAt(createdAt == null ? null : createdAt.toLocalDateTime());
        return riskType;
    }
}
