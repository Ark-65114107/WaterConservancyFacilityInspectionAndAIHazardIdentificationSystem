package com.waterinspection.util;

import com.waterinspection.common.AppConstants;

import javax.servlet.http.HttpServletRequest;

public final class ParamUtils {
    private ParamUtils() {
    }

    public static String getString(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? null : value.trim();
    }

    public static String requireString(HttpServletRequest request, String name) {
        String value = getString(request, name);
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException(name + " cannot be empty");
        }
        return value;
    }

    public static Long getLong(HttpServletRequest request, String name) {
        String value = getString(request, name);
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return Long.valueOf(value);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(name + " must be a number");
        }
    }

    public static long requireLong(HttpServletRequest request, String name) {
        Long value = getLong(request, name);
        if (value == null) {
            throw new IllegalArgumentException(name + " cannot be empty");
        }
        return value;
    }

    public static int getInt(HttpServletRequest request, String name, int defaultValue) {
        String value = getString(request, name);
        if (value == null || value.isBlank()) {
            return defaultValue;
        }
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(name + " must be an integer");
        }
    }

    public static int pageNo(HttpServletRequest request) {
        String page = getString(request, "page");
        if (page != null && !page.isBlank()) {
            return Math.max(AppConstants.DEFAULT_PAGE_NO, getInt(request, "page", AppConstants.DEFAULT_PAGE_NO));
        }
        return Math.max(AppConstants.DEFAULT_PAGE_NO, getInt(request, "pageNo", AppConstants.DEFAULT_PAGE_NO));
    }

    public static int pageSize(HttpServletRequest request) {
        int pageSize = getInt(request, "pageSize", AppConstants.DEFAULT_PAGE_SIZE);
        if (pageSize < 1) {
            return AppConstants.DEFAULT_PAGE_SIZE;
        }
        return Math.min(pageSize, AppConstants.MAX_PAGE_SIZE);
    }

    public static int offset(int pageNo, int pageSize) {
        return (Math.max(pageNo, 1) - 1) * Math.max(pageSize, 1);
    }
}
