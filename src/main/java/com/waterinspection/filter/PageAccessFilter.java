package com.waterinspection.filter;

import com.waterinspection.common.AppConstants;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

public class PageAccessFilter implements Filter {
    private static final Set<String> ALL_ROLES = roles("ADMIN", "INSPECTOR", "HANDLER");
    private static final Map<String, Set<String>> PAGE_ROLES;

    static {
        Map<String, Set<String>> pageRoles = new HashMap<>();
        pageRoles.put("/pages/dashboard.jsp", ALL_ROLES);
        pageRoles.put("/pages/tasks.jsp", roles("ADMIN", "INSPECTOR"));
        pageRoles.put("/pages/records.jsp", roles("ADMIN", "INSPECTOR"));
        pageRoles.put("/pages/work-orders.jsp", roles("ADMIN", "HANDLER"));
        pageRoles.put("/pages/users.jsp", roles("ADMIN"));
        pageRoles.put("/pages/facility-types.jsp", roles("ADMIN"));
        pageRoles.put("/pages/locations.jsp", roles("ADMIN"));
        pageRoles.put("/pages/risk-types.jsp", roles("ADMIN"));
        pageRoles.put("/pages/ai-risk.jsp", roles("ADMIN"));
        PAGE_ROLES = Collections.unmodifiableMap(pageRoles);
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        String path = path(httpRequest);

        if ("/pages/login.jsp".equals(path)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = httpRequest.getSession(false);
        String role = session == null ? null : (String) session.getAttribute(AppConstants.CURRENT_USER_ROLE);
        if (session == null || session.getAttribute(AppConstants.CURRENT_USER) == null || role == null) {
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/pages/login.jsp");
            return;
        }

        Set<String> allowedRoles = PAGE_ROLES.get(path);
        if (allowedRoles != null && !allowedRoles.contains(role)) {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        chain.doFilter(request, response);
    }

    private static Set<String> roles(String... roles) {
        return Collections.unmodifiableSet(new HashSet<>(Arrays.asList(roles)));
    }

    private String path(HttpServletRequest request) {
        String uri = request.getRequestURI();
        String contextPath = request.getContextPath();
        return uri.substring(contextPath.length());
    }
}
