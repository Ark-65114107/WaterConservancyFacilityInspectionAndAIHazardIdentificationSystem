package com.waterinspection.service;

import com.waterinspection.common.PageResult;
import com.waterinspection.dao.UserDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.User;
import com.waterinspection.util.ParamUtils;
import com.waterinspection.util.PasswordUtils;

import java.util.Set;

public class UserManagementService {
    public static final String DEFAULT_RESET_PASSWORD = "123456";

    private static final Set<String> ROLES = Set.of("ADMIN", "INSPECTOR", "HANDLER");
    private static final Set<String> STATUSES = Set.of("ENABLED", "DISABLED");

    private final UserDao userDao = new UserDao();

    public PageResult<User> listUsers(UserSession operator, String keyword, String role, String status, int pageNo, int pageSize) {
        requireAdmin(operator);
        validateOptionalRole(role);
        validateOptionalStatus(status);
        return JdbcUtils.execute(connection -> {
            long total = userDao.count(connection, keyword, role, status);
            return new PageResult<>(total, pageNo, pageSize,
                    userDao.list(connection, keyword, role, status, ParamUtils.offset(pageNo, pageSize), pageSize));
        });
    }

    public User getUser(UserSession operator, long id) {
        requireAdmin(operator);
        return JdbcUtils.execute(connection -> {
            User user = userDao.findById(connection, id);
            if (user == null) {
                throw new IllegalArgumentException("用户不存在");
            }
            return user;
        });
    }

    public User createUser(UserSession operator, String username, String password, String realName, String role, String phone) {
        requireAdmin(operator);
        validateUserInput(username, realName, role);
        if (password == null || password.isBlank()) {
            throw new IllegalArgumentException("password cannot be empty");
        }
        return JdbcUtils.execute(connection -> {
            if (userDao.existsUsername(connection, username, null)) {
                throw new IllegalArgumentException("账号已存在");
            }
            User user = new User();
            user.setUsername(username.trim());
            user.setPasswordHash(PasswordUtils.sha256(password));
            user.setRealName(realName.trim());
            user.setRole(role.trim());
            user.setPhone(emptyToNull(phone));
            user.setStatus("ENABLED");
            long id = userDao.create(connection, user);
            return userDao.findById(connection, id);
        });
    }

    public User updateUser(UserSession operator, long id, String username, String realName, String role, String phone) {
        requireAdmin(operator);
        validateUserInput(username, realName, role);
        return JdbcUtils.execute(connection -> {
            User existing = userDao.findById(connection, id);
            if (existing == null) {
                throw new IllegalArgumentException("用户不存在");
            }
            if (userDao.existsUsername(connection, username, id)) {
                throw new IllegalArgumentException("账号已存在");
            }
            existing.setUsername(username.trim());
            existing.setRealName(realName.trim());
            existing.setRole(role.trim());
            existing.setPhone(emptyToNull(phone));
            userDao.updateProfile(connection, existing);
            return userDao.findById(connection, id);
        });
    }

    public User enableUser(UserSession operator, long id) {
        return updateStatus(operator, id, "ENABLED");
    }

    public User disableUser(UserSession operator, long id) {
        requireAdmin(operator);
        if (operator.getUserId() != null && operator.getUserId() == id) {
            throw new IllegalArgumentException("不能停用当前登录用户");
        }
        return updateStatus(operator, id, "DISABLED");
    }

    public User resetPassword(UserSession operator, long id) {
        requireAdmin(operator);
        return JdbcUtils.execute(connection -> {
            User user = userDao.findById(connection, id);
            if (user == null) {
                throw new IllegalArgumentException("用户不存在");
            }
            userDao.updatePassword(connection, id, PasswordUtils.sha256(DEFAULT_RESET_PASSWORD));
            return userDao.findById(connection, id);
        });
    }

    private User updateStatus(UserSession operator, long id, String status) {
        requireAdmin(operator);
        return JdbcUtils.execute(connection -> {
            User user = userDao.findById(connection, id);
            if (user == null) {
                throw new IllegalArgumentException("用户不存在");
            }
            userDao.updateStatus(connection, id, status);
            return userDao.findById(connection, id);
        });
    }

    private void requireAdmin(UserSession operator) {
        if (operator == null || !"ADMIN".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权访问用户管理");
        }
    }

    private void validateUserInput(String username, String realName, String role) {
        if (username == null || username.isBlank()) {
            throw new IllegalArgumentException("username cannot be empty");
        }
        if (realName == null || realName.isBlank()) {
            throw new IllegalArgumentException("realName cannot be empty");
        }
        validateRequiredRole(role);
    }

    private void validateRequiredRole(String role) {
        if (role == null || role.isBlank() || !ROLES.contains(role.trim())) {
            throw new IllegalArgumentException("role is invalid");
        }
    }

    private void validateOptionalRole(String role) {
        if (role != null && !role.isBlank()) {
            validateRequiredRole(role);
        }
    }

    private void validateOptionalStatus(String status) {
        if (status != null && !status.isBlank() && !STATUSES.contains(status.trim())) {
            throw new IllegalArgumentException("status is invalid");
        }
    }

    private String emptyToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
