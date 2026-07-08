package com.waterinspection.dao;

import com.waterinspection.model.User;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;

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
