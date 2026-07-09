package com.waterinspection.dao;

import com.waterinspection.model.FacilityType;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class FacilityTypeDao extends BaseDao {
    public FacilityType findByCode(Connection connection, String typeCode) {
        String sql = "SELECT type_code, type_name, description, sort_order, enabled, created_at "
                + "FROM facility_type_dict WHERE type_code = ?";
        return queryOne(connection, sql, this::mapFacilityType, typeCode);
    }

    public List<FacilityType> list(Connection connection, String keyword, Boolean enabled, int offset, int pageSize) {
        StringBuilder sql = new StringBuilder("SELECT type_code, type_name, description, sort_order, enabled, created_at FROM facility_type_dict WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, enabled);
        sql.append(" ORDER BY sort_order ASC, type_code ASC LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add(offset);
        return query(connection, sql.toString(), this::mapFacilityType, params.toArray());
    }

    public long count(Connection connection, String keyword, Boolean enabled) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM facility_type_dict WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, enabled);
        return count(connection, sql.toString(), params.toArray());
    }

    public boolean existsCode(Connection connection, String typeCode) {
        String sql = "SELECT COUNT(*) FROM facility_type_dict WHERE type_code = ?";
        return count(connection, sql, typeCode) > 0;
    }

    public int create(Connection connection, FacilityType facilityType) {
        String sql = "INSERT INTO facility_type_dict (type_code, type_name, description, sort_order, enabled) VALUES (?, ?, ?, ?, ?)";
        return update(connection, sql, facilityType.getTypeCode(), facilityType.getTypeName(),
                facilityType.getDescription(), facilityType.getSortOrder(), facilityType.getEnabled() ? 1 : 0);
    }

    public int updateInfo(Connection connection, FacilityType facilityType) {
        String sql = "UPDATE facility_type_dict SET type_name = ?, description = ?, sort_order = ? WHERE type_code = ?";
        return update(connection, sql, facilityType.getTypeName(), facilityType.getDescription(),
                facilityType.getSortOrder(), facilityType.getTypeCode());
    }

    public int updateEnabled(Connection connection, String typeCode, boolean enabled) {
        String sql = "UPDATE facility_type_dict SET enabled = ? WHERE type_code = ?";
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

    private FacilityType mapFacilityType(ResultSet resultSet) throws SQLException {
        FacilityType facilityType = new FacilityType();
        facilityType.setTypeCode(resultSet.getString("type_code"));
        facilityType.setTypeName(resultSet.getString("type_name"));
        facilityType.setDescription(resultSet.getString("description"));
        facilityType.setSortOrder(resultSet.getInt("sort_order"));
        facilityType.setEnabled(resultSet.getInt("enabled") == 1);
        Timestamp createdAt = resultSet.getTimestamp("created_at");
        facilityType.setCreatedAt(createdAt == null ? null : createdAt.toLocalDateTime());
        return facilityType;
    }
}
