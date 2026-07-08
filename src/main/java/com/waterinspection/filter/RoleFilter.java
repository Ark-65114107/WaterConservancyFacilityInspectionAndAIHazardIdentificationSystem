package com.waterinspection.filter;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.waterinspection.common.ApiResponse;
import com.waterinspection.common.AppConstants;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter("/api/admin/*")
public class RoleFilter implements Filter {
    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);
        String role = session == null ? null : (String) session.getAttribute(AppConstants.CURRENT_USER_ROLE);
        if (!"ADMIN".equals(role)) {
            httpResponse.setStatus(HttpServletResponse.SC_FORBIDDEN);
            httpResponse.setCharacterEncoding("UTF-8");
            httpResponse.setContentType("application/json;charset=UTF-8");
            OBJECT_MAPPER.writeValue(httpResponse.getWriter(), ApiResponse.error(403, "当前用户无权限执行该操作"));
            return;
        }
        chain.doFilter(request, response);
    }
}
