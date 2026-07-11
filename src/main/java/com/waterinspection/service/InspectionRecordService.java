package com.waterinspection.service;

import com.waterinspection.common.PageResult;
import com.waterinspection.dao.InspectionRecordDao;
import com.waterinspection.dao.InspectionTaskDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.RecordQuery;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.InspectionRecord;
import com.waterinspection.model.InspectionTask;

import java.math.BigDecimal;
import java.util.List;

public class InspectionRecordService {
    private final InspectionRecordDao recordDao = new InspectionRecordDao();
    private final InspectionTaskDao taskDao = new InspectionTaskDao();

    public InspectionRecord submitRecord(
            UserSession operator,
            long taskId,
            String content,
            String photoPath,
            String checkInLocation,
            BigDecimal longitude,
            BigDecimal latitude,
            String remark
    ) {
        requireInspector(operator);
        long recordId = JdbcUtils.transaction(connection -> {
            InspectionTask task = taskDao.findById(connection, taskId);
            if (task == null) {
                throw new IllegalArgumentException("任务不存在");
            }
            if (!operator.getUserId().equals(task.getInspectorId())) {
                throw new SecurityException("当前用户无权限提交该任务记录");
            }
            if (!"CHECKED_IN".equals(task.getStatus())) {
                throw new IllegalStateException("任务必须完成打卡后才能提交巡检记录");
            }
            InspectionRecord record = new InspectionRecord();
            record.setTaskId(taskId);
            record.setInspectorId(operator.getUserId());
            record.setContent(content);
            record.setPhotoPath(photoPath);
            record.setCheckInLocation(checkInLocation);
            record.setLongitude(longitude);
            record.setLatitude(latitude);
            record.setRemark(remark);
            long id = recordDao.insert(connection, record);
            int updated = taskDao.completeAfterRecord(connection, taskId, operator.getUserId());
            if (updated == 0) {
                throw new IllegalStateException("任务状态更新失败");
            }
            return id;
        });
        return getRecord(operator, recordId);
    }

    public PageResult<InspectionRecord> listRecords(UserSession operator, RecordQuery query) {
        requireAdminOrInspector(operator);
        if (!"ADMIN".equals(operator.getRole())) {
            query.setInspectorId(operator.getUserId());
        }
        return JdbcUtils.execute(connection -> {
            long total = recordDao.countRecords(connection, query);
            List<InspectionRecord> records = recordDao.list(connection, query);
            return new PageResult<>(total, query.getPageNo(), query.getPageSize(), records);
        });
    }

    public InspectionRecord getRecord(UserSession operator, long recordId) {
        requireAdminOrInspector(operator);
        InspectionRecord record = JdbcUtils.execute(connection -> recordDao.findById(connection, recordId));
        if (record == null) {
            throw new IllegalArgumentException("巡检记录不存在");
        }
        if (!"ADMIN".equals(operator.getRole()) && !operator.getUserId().equals(record.getInspectorId())) {
            throw new SecurityException("当前用户无权限查看该巡检记录");
        }
        return record;
    }

    private void requireAdminOrInspector(UserSession operator) {
        if (!"ADMIN".equals(operator.getRole()) && !"INSPECTOR".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权限执行该操作");
        }
    }

    private void requireInspector(UserSession operator) {
        if (!"INSPECTOR".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权限执行该操作");
        }
    }
}
