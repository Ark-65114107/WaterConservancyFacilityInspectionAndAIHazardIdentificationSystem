package com.waterinspection.dao;

import com.waterinspection.model.User;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class UserDao extends BaseDao {
    public User findByUsername(Connection connection, String username) {
        String sql = "SELECT id, username, password_hash, real_name, role, phone, status, created_at, updated_at "
                + "FROM sys_user WHERE username = ?";
        return queryOne(connection, sql, this::mapUser, username);
    }

    public User findById(Connection connection, long id) {
        String sql = "SELECT id, username, password_hash, real_name, role, phone, status, created_at, updated_at "
                + "FROM sys_user WHERE id = ?";
        return queryOne(connection, sql, this::mapUser, id);
    }

    public List<User> list(Connection connection, String keyword, String role, String status, int offset, int pageSize) {
        StringBuilder sql = new StringBuilder("SELECT id, username, password_hash, real_name, role, phone, status, created_at, updated_at FROM sys_user WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, role, status);
        sql.append(" ORDER BY id DESC LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add(offset);
        return query(connection, sql.toString(), this::mapUser, params.toArray());
    }

    public long count(Connection connection, String keyword, String role, String status) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM sys_user WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, role, status);
        return count(connection, sql.toString(), params.toArray());
    }

    public boolean existsUsername(Connection connection, String username, Long excludeId) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM sys_user WHERE username = ?");
        List<Object> params = new ArrayList<>();
        params.add(username);
        if (excludeId != null) {
            sql.append(" AND id <> ?");
            params.add(excludeId);
        }
        return count(connection, sql.toString(), params.toArray()) > 0;
    }

    public long create(Connection connection, User user) {
        String sql = "INSERT INTO sys_user (username, password_hash, real_name, role, phone, status) VALUES (?, ?, ?, ?, ?, ?)";
        return insertAndReturnId(connection, sql, user.getUsername(), user.getPasswordHash(), user.getRealName(),
                user.getRole(), user.getPhone(), user.getStatus());
    }

    public int updateProfile(Connection connection, User user) {
        String sql = "UPDATE sys_user SET username = ?, real_name = ?, role = ?, phone = ? WHERE id = ?";
        return update(connection, sql, user.getUsername(), user.getRealName(), user.getRole(), user.getPhone(), user.getId());
    }

    public int updateStatus(Connection connection, long id, String status) {
        String sql = "UPDATE sys_user SET status = ? WHERE id = ?";
        return update(connection, sql, status, id);
    }

    public int updatePassword(Connection connection, long id, String passwordHash) {
        String sql = "UPDATE sys_user SET password_hash = ? WHERE id = ?";
        return update(connection, sql, passwordHash, id);
    }

    private void appendFilters(StringBuilder sql, List<Object> params, String keyword, String role, String status) {
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (username LIKE ? OR real_name LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
        }
        if (role != null && !role.isBlank()) {
            sql.append(" AND role = ?");
            params.add(role.trim());
        }
        if (status != null && !status.isBlank()) {
            sql.append(" AND status = ?");
            params.add(status.trim());
        }
    }

    private User mapUser(ResultSet resultSet) throws SQLException {
        User user = new User();
        user.setId(resultSet.getLong("id"));
        user.setUsername(resultSet.getString("username"));
        user.setPasswordHash(resultSet.getString("password_hash"));
        user.setRealName(resultSet.getString("real_name"));
        user.setRole(resultSet.getString("role"));
        user.setPhone(resultSet.getString("phone"));
        user.setStatus(resultSet.getString("status"));
        Timestamp createdAt = resultSet.getTimestamp("created_at");
        Timestamp updatedAt = resultSet.getTimestamp("updated_at");
        user.setCreatedAt(createdAt == null ? null : createdAt.toLocalDateTime());
        user.setUpdatedAt(updatedAt == null ? null : updatedAt.toLocalDateTime());
        return user;
    }
}
