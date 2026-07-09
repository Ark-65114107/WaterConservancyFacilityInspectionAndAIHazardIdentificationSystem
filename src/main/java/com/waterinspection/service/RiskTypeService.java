package com.waterinspection.service;

import com.waterinspection.common.PageResult;
import com.waterinspection.dao.RiskTypeDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.RiskType;
import com.waterinspection.util.ParamUtils;

public class RiskTypeService {
    private final RiskTypeDao riskTypeDao = new RiskTypeDao();

    public PageResult<RiskType> listRiskTypes(UserSession operator, String keyword, Boolean enabled, int pageNo, int pageSize) {
        requireLogin(operator);
        return JdbcUtils.execute(connection -> {
            long total = riskTypeDao.count(connection, keyword, enabled);
            return new PageResult<>(total, pageNo, pageSize,
                    riskTypeDao.list(connection, keyword, enabled, ParamUtils.offset(pageNo, pageSize), pageSize));
        });
    }

    public RiskType getRiskType(UserSession operator, String typeCode) {
        requireLogin(operator);
        String code = requireTypeCode(typeCode);
        return JdbcUtils.execute(connection -> {
            RiskType riskType = riskTypeDao.findByCode(connection, code);
            if (riskType == null) {
                throw new IllegalArgumentException("隐患类型不存在");
            }
            return riskType;
        });
    }

    public RiskType createRiskType(UserSession operator, String typeCode, String typeName, String description, int sortOrder) {
        requireAdmin(operator);
        String code = requireTypeCode(typeCode);
        String name = requireTypeName(typeName);
        return JdbcUtils.execute(connection -> {
            if (riskTypeDao.existsCode(connection, code)) {
                throw new IllegalArgumentException("隐患类型编码已存在");
            }
            RiskType riskType = new RiskType();
            riskType.setTypeCode(code);
            riskType.setTypeName(name);
            riskType.setDescription(emptyToNull(description));
            riskType.setSortOrder(sortOrder);
            riskType.setEnabled(true);
            riskTypeDao.create(connection, riskType);
            return riskTypeDao.findByCode(connection, code);
        });
    }

    public RiskType updateRiskType(UserSession operator, String typeCode, String typeName, String description,
                                   int sortOrder, Boolean enabled) {
        requireAdmin(operator);
        String code = requireTypeCode(typeCode);
        String name = requireTypeName(typeName);
        return JdbcUtils.execute(connection -> {
            RiskType existing = riskTypeDao.findByCode(connection, code);
            if (existing == null) {
                throw new IllegalArgumentException("隐患类型不存在");
            }
            existing.setTypeName(name);
            existing.setDescription(emptyToNull(description));
            existing.setSortOrder(sortOrder);
            riskTypeDao.updateInfo(connection, existing);
            if (enabled != null) {
                riskTypeDao.updateEnabled(connection, code, enabled);
            }
            return riskTypeDao.findByCode(connection, code);
        });
    }

    public RiskType enableRiskType(UserSession operator, String typeCode) {
        return updateEnabled(operator, typeCode, true);
    }

    public RiskType disableRiskType(UserSession operator, String typeCode) {
        return updateEnabled(operator, typeCode, false);
    }

    private RiskType updateEnabled(UserSession operator, String typeCode, boolean enabled) {
        requireAdmin(operator);
        String code = requireTypeCode(typeCode);
        return JdbcUtils.execute(connection -> {
            RiskType existing = riskTypeDao.findByCode(connection, code);
            if (existing == null) {
                throw new IllegalArgumentException("隐患类型不存在");
            }
            riskTypeDao.updateEnabled(connection, code, enabled);
            return riskTypeDao.findByCode(connection, code);
        });
    }

    private void requireLogin(UserSession operator) {
        if (operator == null) {
            throw new SecurityException("请先登录");
        }
    }

    private void requireAdmin(UserSession operator) {
        if (operator == null || !"ADMIN".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权管理隐患类型");
        }
    }

    private String requireTypeCode(String typeCode) {
        if (typeCode == null || typeCode.isBlank()) {
            throw new IllegalArgumentException("typeCode cannot be empty");
        }
        String value = typeCode.trim().toUpperCase();
        if (!value.matches("[A-Z0-9_]{2,50}")) {
            throw new IllegalArgumentException("typeCode must be 2-50 chars and only contain uppercase letters, digits or underscore");
        }
        return value;
    }

    private String requireTypeName(String typeName) {
        if (typeName == null || typeName.isBlank()) {
            throw new IllegalArgumentException("typeName cannot be empty");
        }
        String value = typeName.trim();
        if (value.length() > 50) {
            throw new IllegalArgumentException("typeName is too long");
        }
        return value;
    }

    private String emptyToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
