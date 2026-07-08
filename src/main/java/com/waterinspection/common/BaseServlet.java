package com.waterinspection.common;

import com.fasterxml.jackson.databind.ObjectMapper;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

public abstract class BaseServlet extends HttpServlet {
    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();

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

    private int toHttpStatus(int code) {
        if (code >= 400 && code <= 599) {
            return code;
        }
        return HttpServletResponse.SC_OK;
    }
}
