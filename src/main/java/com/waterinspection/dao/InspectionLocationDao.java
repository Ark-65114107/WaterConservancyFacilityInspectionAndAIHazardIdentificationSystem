package com.waterinspection.dao;

import com.waterinspection.model.InspectionLocation;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class InspectionLocationDao extends BaseDao {
    private static final String COLUMNS = "id, location_code, location_name, facility_type, facility_name, "
            + "administrative_area, address, longitude, latitude, description, enabled, created_at, updated_at";

    public InspectionLocation findById(Connection connection, long id) {
        String sql = "SELECT " + COLUMNS + " FROM inspection_location WHERE id = ?";
        return queryOne(connection, sql, this::mapLocation, id);
    }

    public InspectionLocation findByCode(Connection connection, String locationCode) {
        String sql = "SELECT " + COLUMNS + " FROM inspection_location WHERE location_code = ?";
        return queryOne(connection, sql, this::mapLocation, locationCode);
    }

    public boolean existsCode(Connection connection, String locationCode, Long excludeId) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM inspection_location WHERE location_code = ?");
        List<Object> params = new ArrayList<>();
        params.add(locationCode);
        if (excludeId != null) {
            sql.append(" AND id <> ?");
            params.add(excludeId);
        }
        return count(connection, sql.toString(), params.toArray()) > 0;
    }

    public List<InspectionLocation> list(Connection connection, String keyword, String facilityType,
                                         Boolean enabled, int offset, int pageSize) {
        StringBuilder sql = new StringBuilder("SELECT " + COLUMNS + " FROM inspection_location WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, facilityType, enabled);
        sql.append(" ORDER BY enabled DESC, updated_at DESC, id DESC LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add(offset);
        return query(connection, sql.toString(), this::mapLocation, params.toArray());
    }

    public long count(Connection connection, String keyword, String facilityType, Boolean enabled) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM inspection_location WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, facilityType, enabled);
        return count(connection, sql.toString(), params.toArray());
    }

    public long create(Connection connection, InspectionLocation location) {
        String sql = "INSERT INTO inspection_location (location_code, location_name, facility_type, facility_name, "
                + "administrative_area, address, longitude, latitude, description, enabled) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        return insertAndReturnId(connection, sql, location.getLocationCode(), location.getLocationName(),
                location.getFacilityType(), location.getFacilityName(), location.getAdministrativeArea(),
                location.getAddress(), location.getLongitude(), location.getLatitude(), location.getDescription(),
                location.getEnabled() ? 1 : 0);
    }

    public int updateInfo(Connection connection, InspectionLocation location) {
        String sql = "UPDATE inspection_location SET location_code = ?, location_name = ?, facility_type = ?, "
                + "facility_name = ?, administrative_area = ?, address = ?, longitude = ?, latitude = ?, "
                + "description = ?, enabled = ? WHERE id = ?";
        return update(connection, sql, location.getLocationCode(), location.getLocationName(),
                location.getFacilityType(), location.getFacilityName(), location.getAdministrativeArea(),
                location.getAddress(), location.getLongitude(), location.getLatitude(), location.getDescription(),
                location.getEnabled() ? 1 : 0, location.getId());
    }

    public int updateEnabled(Connection connection, long id, boolean enabled) {
        String sql = "UPDATE inspection_location SET enabled = ? WHERE id = ?";
        return update(connection, sql, enabled ? 1 : 0, id);
    }

    private void appendFilters(StringBuilder sql, List<Object> params, String keyword, String facilityType,
                               Boolean enabled) {
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (location_code LIKE ? OR location_name LIKE ? OR facility_name LIKE ? OR address LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (facilityType != null && !facilityType.isBlank()) {
            sql.append(" AND facility_type = ?");
            params.add(facilityType.trim().toUpperCase());
        }
        if (enabled != null) {
            sql.append(" AND enabled = ?");
            params.add(enabled ? 1 : 0);
        }
    }

    private InspectionLocation mapLocation(ResultSet resultSet) throws SQLException {
        InspectionLocation location = new InspectionLocation();
        location.setId(resultSet.getLong("id"));
        location.setLocationCode(resultSet.getString("location_code"));
        location.setLocationName(resultSet.getString("location_name"));
        location.setFacilityType(resultSet.getString("facility_type"));
        location.setFacilityName(resultSet.getString("facility_name"));
        location.setAdministrativeArea(resultSet.getString("administrative_area"));
        location.setAddress(resultSet.getString("address"));
        location.setLongitude(resultSet.getBigDecimal("longitude"));
        location.setLatitude(resultSet.getBigDecimal("latitude"));
        location.setDescription(resultSet.getString("description"));
        location.setEnabled(resultSet.getInt("enabled") == 1);
        Timestamp createdAt = resultSet.getTimestamp("created_at");
        Timestamp updatedAt = resultSet.getTimestamp("updated_at");
        location.setCreatedAt(createdAt == null ? null : createdAt.toLocalDateTime());
        location.setUpdatedAt(updatedAt == null ? null : updatedAt.toLocalDateTime());
        return location;
    }
}
