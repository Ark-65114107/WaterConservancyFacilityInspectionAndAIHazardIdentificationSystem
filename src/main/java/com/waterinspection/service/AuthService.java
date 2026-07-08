package com.waterinspection.service;

import com.waterinspection.dao.UserDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.User;
import com.waterinspection.util.PasswordUtils;

public class AuthService {
    private final UserDao userDao = new UserDao();

    public UserSession login(String username, String password) {
        User user = JdbcUtils.execute(connection -> userDao.findByUsername(connection, username));
        if (user == null) {
            throw new IllegalArgumentException("账号或密码错误");
        }
        if (!"ENABLED".equals(user.getStatus())) {
            throw new IllegalArgumentException("账号已被禁用");
        }
        if (!PasswordUtils.matches(password, user.getPasswordHash())) {
            throw new IllegalArgumentException("账号或密码错误");
        }
        return toSession(user);
    }

    public UserSession findSessionUser(long userId) {
        User user = JdbcUtils.execute(connection -> userDao.findById(connection, userId));
        if (user == null || !"ENABLED".equals(user.getStatus())) {
            return null;
        }
        return toSession(user);
    }

    private UserSession toSession(User user) {
        return new UserSession(user.getId(), user.getUsername(), user.getRealName(), user.getRole());
    }
}
