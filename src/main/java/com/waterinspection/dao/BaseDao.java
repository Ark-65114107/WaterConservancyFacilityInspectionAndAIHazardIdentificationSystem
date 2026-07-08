package com.waterinspection.dao;

import com.waterinspection.db.DataAccessException;
import com.waterinspection.db.RowMapper;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public abstract class BaseDao {
    protected int update(Connection connection, String sql, Object... params) {
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            bind(statement, params);
            return statement.executeUpdate();
        } catch (SQLException e) {
            throw new DataAccessException("Failed to execute update", e);
        }
    }

    protected long insertAndReturnId(Connection connection, String sql, Object... params) {
        try (PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            bind(statement, params);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getLong(1);
                }
                throw new DataAccessException("Insert succeeded but no generated key was returned", null);
            }
        } catch (SQLException e) {
            throw new DataAccessException("Failed to execute insert", e);
        }
    }

    protected <T> List<T> query(Connection connection, String sql, RowMapper<T> mapper, Object... params) {
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            bind(statement, params);
            try (ResultSet resultSet = statement.executeQuery()) {
                List<T> results = new ArrayList<>();
                while (resultSet.next()) {
                    results.add(mapper.mapRow(resultSet));
                }
                return results;
            }
        } catch (SQLException e) {
            throw new DataAccessException("Failed to execute query", e);
        }
    }

    protected <T> T queryOne(Connection connection, String sql, RowMapper<T> mapper, Object... params) {
        List<T> results = query(connection, sql, mapper, params);
        return results.isEmpty() ? null : results.get(0);
    }

    protected long count(Connection connection, String sql, Object... params) {
        Long value = queryOne(connection, sql, rs -> rs.getLong(1), params);
        return value == null ? 0L : value;
    }

    private void bind(PreparedStatement statement, Object... params) throws SQLException {
        if (params == null) {
            return;
        }
        for (int i = 0; i < params.length; i++) {
            statement.setObject(i + 1, params[i]);
        }
    }
}
