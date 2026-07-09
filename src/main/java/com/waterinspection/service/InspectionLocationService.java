package com.waterinspection.service;

import com.waterinspection.common.PageResult;
import com.waterinspection.dao.FacilityTypeDao;
import com.waterinspection.dao.InspectionLocationDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.FacilityType;
import com.waterinspection.model.InspectionLocation;
import com.waterinspection.util.ParamUtils;

import java.math.BigDecimal;

public class InspectionLocationService {
    private final InspectionLocationDao locationDao = new InspectionLocationDao();
    private final FacilityTypeDao facilityTypeDao = new FacilityTypeDao();

    public PageResult<InspectionLocation> listLocations(UserSession operator, String keyword, String facilityType,
                                                        Boolean enabled, int pageNo, int pageSize) {
        requireLogin(operator);
        String type = emptyToNull(facilityType);
        return JdbcUtils.execute(connection -> {
            long total = locationDao.count(connection, keyword, type, enabled);
            return new PageResult<>(total, pageNo, pageSize,
                    locationDao.list(connection, keyword, type, enabled, ParamUtils.offset(pageNo, pageSize), pageSize));
        });
    }

    public InspectionLocation getLocation(UserSession operator, long id) {
        requireLogin(operator);
        return JdbcUtils.execute(connection -> {
            InspectionLocation location = locationDao.findById(connection, id);
            if (location == null) {
                throw new IllegalArgumentException("巡检地点不存在");
            }
            return location;
        });
    }

    public InspectionLocation createLocation(UserSession operator, InspectionLocation location) {
        requireAdmin(operator);
        normalizeAndValidate(location, true);
        return JdbcUtils.execute(connection -> {
            if (locationDao.existsCode(connection, location.getLocationCode(), null)) {
                throw new IllegalArgumentException("巡检地点编码已存在");
            }
            FacilityType facilityType = facilityTypeDao.findByCode(connection, location.getFacilityType());
            if (facilityType == null || !Boolean.TRUE.equals(facilityType.getEnabled())) {
                throw new IllegalArgumentException("设施类型不存在或已停用");
            }
            location.setEnabled(true);
            long id = locationDao.create(connection, location);
            return locationDao.findById(connection, id);
        });
    }

    public InspectionLocation updateLocation(UserSession operator, InspectionLocation location, Boolean enabled) {
        requireAdmin(operator);
        if (location.getId() == null || location.getId() < 1) {
            throw new IllegalArgumentException("id cannot be empty");
        }
        normalizeAndValidate(location, false);
        return JdbcUtils.execute(connection -> {
            InspectionLocation existing = locationDao.findById(connection, location.getId());
            if (existing == null) {
                throw new IllegalArgumentException("巡检地点不存在");
            }
            if (locationDao.existsCode(connection, location.getLocationCode(), location.getId())) {
                throw new IllegalArgumentException("巡检地点编码已存在");
            }
            FacilityType facilityType = facilityTypeDao.findByCode(connection, location.getFacilityType());
            if (facilityType == null) {
                throw new IllegalArgumentException("设施类型不存在");
            }
            location.setEnabled(enabled == null ? existing.getEnabled() : enabled);
            locationDao.updateInfo(connection, location);
            return locationDao.findById(connection, location.getId());
        });
    }

    public InspectionLocation enableLocation(UserSession operator, long id) {
        return updateEnabled(operator, id, true);
    }

    public InspectionLocation disableLocation(UserSession operator, long id) {
        return updateEnabled(operator, id, false);
    }

    private InspectionLocation updateEnabled(UserSession operator, long id, boolean enabled) {
        requireAdmin(operator);
        return JdbcUtils.execute(connection -> {
            InspectionLocation existing = locationDao.findById(connection, id);
            if (existing == null) {
                throw new IllegalArgumentException("巡检地点不存在");
            }
            locationDao.updateEnabled(connection, id, enabled);
            return locationDao.findById(connection, id);
        });
    }

    private void normalizeAndValidate(InspectionLocation location, boolean creating) {
        location.setLocationCode(requireCode(location.getLocationCode()));
        location.setLocationName(requireText(location.getLocationName(), "locationName", 100));
        location.setFacilityType(requireCode(location.getFacilityType()));
        location.setFacilityName(requireText(location.getFacilityName(), "facilityName", 100));
        location.setAdministrativeArea(limitText(location.getAdministrativeArea(), "administrativeArea", 100));
        location.setAddress(requireText(location.getAddress(), "address", 255));
        location.setDescription(limitText(location.getDescription(), "description", 500));
        if (creating) {
            location.setEnabled(true);
        }
    }

    private void requireLogin(UserSession operator) {
        if (operator == null) {
            throw new SecurityException("请先登录");
        }
    }

    private void requireAdmin(UserSession operator) {
        if (operator == null || !"ADMIN".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权管理巡检地点");
        }
    }

    private String requireCode(String value) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException("code cannot be empty");
        }
        String code = value.trim().toUpperCase();
        if (!code.matches("[A-Z0-9_-]{2,50}")) {
            throw new IllegalArgumentException("code must be 2-50 chars and only contain uppercase letters, digits, underscore or hyphen");
        }
        return code;
    }

    private String requireText(String value, String name, int maxLength) {
        String text = limitText(value, name, maxLength);
        if (text == null) {
            throw new IllegalArgumentException(name + " cannot be empty");
        }
        return text;
    }

    private String limitText(String value, String name, int maxLength) {
        if (value == null || value.isBlank()) {
            return null;
        }
        String text = value.trim();
        if (text.length() > maxLength) {
            throw new IllegalArgumentException(name + " is too long");
        }
        return text;
    }

    private String emptyToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim().toUpperCase();
    }

    public BigDecimal parseCoordinate(String value, String name) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return new BigDecimal(value.trim());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(name + " must be a number");
        }
    }
}
