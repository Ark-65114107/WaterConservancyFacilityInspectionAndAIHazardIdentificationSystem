package com.waterinspection.db;

import com.waterinspection.config.DbConfig;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class JdbcUtils {
    static {
        try {
            Class.forName(DbConfig.getDriver());
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError(e);
        }
    }

    private JdbcUtils() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DbConfig.getUrl(), DbConfig.getUsername(), DbConfig.getPassword());
    }

    public static <T> T execute(ConnectionCallback<T> callback) {
        try (Connection connection = getConnection()) {
            return callback.doInConnection(connection);
        } catch (SQLException e) {
            throw new DataAccessException("Database operation failed", e);
        }
    }

    public static <T> T transaction(ConnectionCallback<T> callback) {
        Connection connection = null;
        boolean oldAutoCommit = true;
        try {
            connection = getConnection();
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);
            T result = callback.doInConnection(connection);
            connection.commit();
            return result;
        } catch (SQLException e) {
            rollbackQuietly(connection);
            throw new DataAccessException("Database transaction failed", e);
        } finally {
            restoreAutoCommitQuietly(connection, oldAutoCommit);
            closeQuietly(connection);
        }
    }

    private static void rollbackQuietly(Connection connection) {
        if (connection != null) {
            try {
                connection.rollback();
            } catch (SQLException ignored) {
                // Ignore rollback failures and surface the original exception.
            }
        }
    }

    private static void restoreAutoCommitQuietly(Connection connection, boolean autoCommit) {
        if (connection != null) {
            try {
                connection.setAutoCommit(autoCommit);
            } catch (SQLException ignored) {
                // Ignore cleanup failures.
            }
        }
    }

    private static void closeQuietly(Connection connection) {
        if (connection != null) {
            try {
                connection.close();
            } catch (SQLException ignored) {
                // Ignore cleanup failures.
            }
        }
    }
}
