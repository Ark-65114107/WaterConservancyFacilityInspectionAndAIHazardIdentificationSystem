package com.waterinspection.service;

import com.waterinspection.common.PageResult;
import com.waterinspection.dao.FacilityTypeDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.FacilityType;
import com.waterinspection.util.ParamUtils;

public class FacilityTypeService {
    private final FacilityTypeDao facilityTypeDao = new FacilityTypeDao();

    public PageResult<FacilityType> listFacilityTypes(UserSession operator, String keyword, Boolean enabled, int pageNo, int pageSize) {
        requireLogin(operator);
        return JdbcUtils.execute(connection -> {
            long total = facilityTypeDao.count(connection, keyword, enabled);
            return new PageResult<>(total, pageNo, pageSize,
                    facilityTypeDao.list(connection, keyword, enabled, ParamUtils.offset(pageNo, pageSize), pageSize));
        });
    }

    public FacilityType getFacilityType(UserSession operator, String typeCode) {
        requireLogin(operator);
        String code = requireTypeCode(typeCode);
        return JdbcUtils.execute(connection -> {
            FacilityType facilityType = facilityTypeDao.findByCode(connection, code);
            if (facilityType == null) {
                throw new IllegalArgumentException("设施类型不存在");
            }
            return facilityType;
        });
    }

    public FacilityType createFacilityType(UserSession operator, String typeCode, String typeName, String description, int sortOrder) {
        requireAdmin(operator);
        String code = requireTypeCode(typeCode);
        String name = requireTypeName(typeName);
        return JdbcUtils.execute(connection -> {
            if (facilityTypeDao.existsCode(connection, code)) {
                throw new IllegalArgumentException("设施类型编码已存在");
            }
            FacilityType facilityType = new FacilityType();
            facilityType.setTypeCode(code);
            facilityType.setTypeName(name);
            facilityType.setDescription(emptyToNull(description));
            facilityType.setSortOrder(sortOrder);
            facilityType.setEnabled(true);
            facilityTypeDao.create(connection, facilityType);
            return facilityTypeDao.findByCode(connection, code);
        });
    }

    public FacilityType updateFacilityType(UserSession operator, String typeCode, String typeName, String description, int sortOrder) {
        requireAdmin(operator);
        String code = requireTypeCode(typeCode);
        String name = requireTypeName(typeName);
        return JdbcUtils.execute(connection -> {
            FacilityType existing = facilityTypeDao.findByCode(connection, code);
            if (existing == null) {
                throw new IllegalArgumentException("设施类型不存在");
            }
            existing.setTypeName(name);
            existing.setDescription(emptyToNull(description));
            existing.setSortOrder(sortOrder);
            facilityTypeDao.updateInfo(connection, existing);
            return facilityTypeDao.findByCode(connection, code);
        });
    }

    public FacilityType enableFacilityType(UserSession operator, String typeCode) {
        return updateEnabled(operator, typeCode, true);
    }

    public FacilityType disableFacilityType(UserSession operator, String typeCode) {
        return updateEnabled(operator, typeCode, false);
    }

    private FacilityType updateEnabled(UserSession operator, String typeCode, boolean enabled) {
        requireAdmin(operator);
        String code = requireTypeCode(typeCode);
        return JdbcUtils.execute(connection -> {
            FacilityType existing = facilityTypeDao.findByCode(connection, code);
            if (existing == null) {
                throw new IllegalArgumentException("设施类型不存在");
            }
            facilityTypeDao.updateEnabled(connection, code, enabled);
            return facilityTypeDao.findByCode(connection, code);
        });
    }

    private void requireLogin(UserSession operator) {
        if (operator == null) {
            throw new SecurityException("请先登录");
        }
    }

    private void requireAdmin(UserSession operator) {
        if (operator == null || !"ADMIN".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权管理设施类型");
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
