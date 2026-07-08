package com.waterinspection.common;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import com.waterinspection.dto.UserSession;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

public abstract class BaseServlet extends HttpServlet {
    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper().registerModule(new JavaTimeModule());

    protected void writeJson(HttpServletResponse response, Object body) throws IOException {
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        OBJECT_MAPPER.writeValue(response.getWriter(), body);
    }

    protected void writeError(HttpServletResponse response, int code, String message) throws IOException {
        response.setStatus(toHttpStatus(code));
        writeJson(response, ApiResponse.error(code, message));
    }

    protected void forward(String path, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher(path).forward(request, response);
    }

    protected UserSession currentUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }
        Object user = session.getAttribute(AppConstants.CURRENT_USER);
        return user instanceof UserSession ? (UserSession) user : null;
    }

    protected UserSession requireCurrentUser(HttpServletRequest request) {
        UserSession user = currentUser(request);
        if (user == null) {
            throw new IllegalStateException("登录已过期，请重新登录");
        }
        return user;
    }

    private int toHttpStatus(int code) {
        if (code >= 400 && code <= 599) {
            return code;
        }
        return HttpServletResponse.SC_OK;
    }
}
