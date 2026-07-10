package com.waterinspection.service;

import com.waterinspection.common.PageResult;
import com.waterinspection.dao.AiRecognitionResultDao;
import com.waterinspection.dao.InspectionRecordDao;
import com.waterinspection.dao.RiskTypeDao;
import com.waterinspection.dao.RiskWorkOrderDao;
import com.waterinspection.dao.UserDao;
import com.waterinspection.dao.WorkOrderLogDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.UserSession;
import com.waterinspection.dto.WorkOrderQuery;
import com.waterinspection.model.AiRecognitionResult;
import com.waterinspection.model.InspectionRecord;
import com.waterinspection.model.RiskType;
import com.waterinspection.model.RiskWorkOrder;
import com.waterinspection.model.User;
import com.waterinspection.model.WorkOrderLog;
import com.waterinspection.util.TextUtils;

import java.sql.Connection;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Set;
import java.util.concurrent.atomic.AtomicInteger;

public class WorkOrderService {
    private static final Set<String> RISK_LEVELS = Set.of("LOW", "MEDIUM", "HIGH");
    private static final Set<String> SOURCES = Set.of("AI_REVIEW", "MANUAL");
    private static final Set<String> STATUSES = Set.of(
            "PENDING_ASSIGN", "PROCESSING", "PENDING_ACCEPTANCE", "REJECTED", "CLOSED"
    );
    private static final DateTimeFormatter ORDER_FORMATTER = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");
    private static final AtomicInteger ORDER_SEQUENCE = new AtomicInteger(0);

    private final RiskWorkOrderDao workOrderDao = new RiskWorkOrderDao();
    private final WorkOrderLogDao logDao = new WorkOrderLogDao();
    private final InspectionRecordDao recordDao = new InspectionRecordDao();
    private final AiRecognitionResultDao aiDao = new AiRecognitionResultDao();
    private final UserDao userDao = new UserDao();
    private final RiskTypeDao riskTypeDao = new RiskTypeDao();

    public PageResult<RiskWorkOrder> list(UserSession operator, WorkOrderQuery query) {
        requireAdminOrHandler(operator);
        normalizeQuery(operator, query);
        return JdbcUtils.execute(connection -> {
            long total = workOrderDao.countOrders(connection, query);
            List<RiskWorkOrder> records = workOrderDao.list(connection, query);
            return new PageResult<>(total, query.getPageNo(), query.getPageSize(), records);
        });
    }

    public RiskWorkOrder detail(UserSession operator, long workOrderId) {
        requireAdminOrHandler(operator);
        return JdbcUtils.execute(connection -> {
            RiskWorkOrder order = workOrderDao.findById(connection, workOrderId);
            if (order == null) {
                throw new IllegalArgumentException("工单不存在");
            }
            requireOrderVisible(operator, order);
            order.setLogs(logDao.findByWorkOrderId(connection, workOrderId));
            return order;
        });
    }

    public RiskWorkOrder manualCreate(
            UserSession operator,
            long recordId,
            String riskType,
            String riskLevel,
            String riskDescription,
            String rectificationSuggestion
    ) {
        requireAdmin(operator);
        String normalizedRiskLevel = normalizeRiskLevel(riskLevel);
        String description = requireText(riskDescription, "riskDescription cannot be empty");
        long id = JdbcUtils.transaction(connection -> {
            String normalizedRiskType = requireEnabledRiskType(connection, riskType);
            InspectionRecord record = requireRecord(connection, recordId);
            ensureNoOpenDuplicate(connection, recordId, normalizedRiskType);
            RiskWorkOrder order = baseNewOrder(record, normalizedRiskType, normalizedRiskLevel, description, rectificationSuggestion);
            order.setSource("MANUAL");
            order.setManualCreatorId(operator.getUserId());
            order.setConfirmStatus("CONFIRMED");
            order.setConfirmUserId(operator.getUserId());
            order.setConfirmComment("手动创建隐患工单");
            long orderId = workOrderDao.insert(connection, order);
            insertLog(connection, orderId, operator.getUserId(), "CREATE", null, "PENDING_ASSIGN", "手动创建工单");
            return orderId;
        });
        return detail(operator, id);
    }

    public RiskWorkOrder createFromAiReview(
            UserSession operator,
            long aiResultId,
            String riskType,
            String riskLevel,
            String riskDescription,
            String rectificationSuggestion,
            String confirmComment
    ) {
        requireAdmin(operator);
        String normalizedRiskLevel = normalizeRiskLevel(riskLevel);
        long id = JdbcUtils.transaction(connection -> {
            AiRecognitionResult aiResult = aiDao.findById(connection, aiResultId);
            if (aiResult == null) {
                throw new IllegalArgumentException("AI 识别结果不存在");
            }
            if (!"CONFIRMED".equals(aiResult.getReviewStatus())) {
                throw new IllegalStateException("仅人工确认存在隐患的 AI 结果可以生成工单");
            }
            String normalizedRiskType = requireEnabledRiskType(connection,
                    TextUtils.isBlank(riskType) ? aiResult.getRiskType() : riskType);
            if ("NORMAL".equals(normalizedRiskType)) {
                throw new IllegalArgumentException("正常结果不能生成隐患工单");
            }
            if (workOrderDao.existsByAiResultId(connection, aiResultId)) {
                throw new IllegalStateException("该 AI 识别结果已生成工单");
            }
            ensureNoOpenDuplicate(connection, aiResult.getRecordId(), normalizedRiskType);
            InspectionRecord record = requireRecord(connection, aiResult.getRecordId());
            String description = requireText(
                    TextUtils.isBlank(riskDescription) ? aiResult.getDescription() : riskDescription,
                    "riskDescription cannot be empty"
            );
            RiskWorkOrder order = baseNewOrder(record, normalizedRiskType, normalizedRiskLevel, description, rectificationSuggestion);
            order.setAiResultId(aiResultId);
            order.setSource("AI_REVIEW");
            order.setConfirmStatus("CONFIRMED");
            order.setConfirmUserId(operator.getUserId());
            order.setConfirmComment(TextUtils.trimToNull(confirmComment));
            long orderId = workOrderDao.insert(connection, order);
            insertLog(connection, orderId, operator.getUserId(), "CREATE", null, "PENDING_ASSIGN", "AI 复核确认后创建工单");
            return orderId;
        });
        return detail(operator, id);
    }

    public RiskWorkOrder assign(UserSession operator, long workOrderId, long handlerId) {
        requireAdmin(operator);
        long id = JdbcUtils.transaction(connection -> {
            RiskWorkOrder order = requireOrder(connection, workOrderId);
            if (!"PENDING_ASSIGN".equals(order.getStatus())) {
                throw new IllegalStateException("当前工单状态不允许分派");
            }
            User handler = userDao.findById(connection, handlerId);
            if (handler == null || !"HANDLER".equals(handler.getRole()) || !"ENABLED".equals(handler.getStatus())) {
                throw new IllegalArgumentException("处置人员不存在或不可用");
            }
            int updated = workOrderDao.assign(connection, workOrderId, handlerId);
            if (updated == 0) {
                throw new IllegalStateException("工单分派失败");
            }
            insertLog(connection, workOrderId, operator.getUserId(), "ASSIGN", order.getStatus(), "PROCESSING",
                    "分派给处置人员：" + handler.getRealName());
            return workOrderId;
        });
        return detail(operator, id);
    }

    public RiskWorkOrder handle(UserSession operator, long workOrderId, String handleResult, String handlePhotoPath) {
        requireHandler(operator);
        long id = JdbcUtils.transaction(connection -> {
            RiskWorkOrder order = requireOrder(connection, workOrderId);
            if (!operator.getUserId().equals(order.getHandlerId())) {
                throw new SecurityException("当前用户无权处置该工单");
            }
            if (!"PROCESSING".equals(order.getStatus())) {
                throw new IllegalStateException("当前工单状态不允许提交处置结果");
            }
            String result = requireText(handleResult, "handleResult cannot be empty");
            int updated = workOrderDao.handle(connection, workOrderId, result, TextUtils.trimToNull(handlePhotoPath));
            if (updated == 0) {
                throw new IllegalStateException("处置结果提交失败");
            }
            insertLog(connection, workOrderId, operator.getUserId(), "HANDLE", order.getStatus(), "PENDING_ACCEPTANCE", result);
            return workOrderId;
        });
        return detail(operator, id);
    }

    public RiskWorkOrder acceptance(UserSession operator, long workOrderId, String result, String comment) {
        requireAdmin(operator);
        String normalizedResult = requireText(result, "result cannot be empty");
        long id = JdbcUtils.transaction(connection -> {
            RiskWorkOrder order = requireOrder(connection, workOrderId);
            if (!"PENDING_ACCEPTANCE".equals(order.getStatus())) {
                throw new IllegalStateException("当前工单状态不允许验收");
            }
            if ("PASS".equalsIgnoreCase(normalizedResult)) {
                String acceptanceResult = TextUtils.trimToNull(comment);
                int updated = workOrderDao.close(connection, workOrderId, acceptanceResult);
                if (updated == 0) {
                    throw new IllegalStateException("工单验收关闭失败");
                }
                insertLog(connection, workOrderId, operator.getUserId(), "ACCEPT_PASS", order.getStatus(), "CLOSED",
                        acceptanceResult);
            } else if ("REJECT".equalsIgnoreCase(normalizedResult)) {
                String acceptanceResult = requireText(comment, "comment cannot be empty when acceptance is rejected");
                int updated = workOrderDao.rejectAcceptance(connection, workOrderId, acceptanceResult);
                if (updated == 0) {
                    throw new IllegalStateException("工单验收驳回失败");
                }
                insertLog(connection, workOrderId, operator.getUserId(), "ACCEPT_REJECT", order.getStatus(), "PROCESSING",
                        acceptanceResult);
            } else {
                throw new IllegalArgumentException("result must be PASS or REJECT");
            }
            return workOrderId;
        });
        return detail(operator, id);
    }

    private RiskWorkOrder baseNewOrder(
            InspectionRecord record,
            String riskType,
            String riskLevel,
            String riskDescription,
            String rectificationSuggestion
    ) {
        RiskWorkOrder order = new RiskWorkOrder();
        order.setOrderNo(generateOrderNo());
        order.setTaskId(record.getTaskId());
        order.setRecordId(record.getId());
        order.setRiskType(riskType);
        order.setRiskLevel(riskLevel);
        order.setRiskDescription(riskDescription);
        order.setRectificationSuggestion(TextUtils.trimToNull(rectificationSuggestion));
        order.setStatus("PENDING_ASSIGN");
        return order;
    }

    private void normalizeQuery(UserSession operator, WorkOrderQuery query) {
        if (!"ADMIN".equals(operator.getRole())) {
            query.setHandlerId(operator.getUserId());
        }
        if (!TextUtils.isBlank(query.getStatus()) && !STATUSES.contains(query.getStatus())) {
            throw new IllegalArgumentException("status is invalid");
        }
        if (!TextUtils.isBlank(query.getRiskType())) {
            query.setRiskType(normalizeRiskTypeCode(query.getRiskType()));
        }
        if (!TextUtils.isBlank(query.getRiskLevel())) {
            query.setRiskLevel(normalizeRiskLevel(query.getRiskLevel()));
        }
        if (!TextUtils.isBlank(query.getSource()) && !SOURCES.contains(query.getSource())) {
            throw new IllegalArgumentException("source is invalid");
        }
    }

    private InspectionRecord requireRecord(Connection connection, long recordId) {
        InspectionRecord record = recordDao.findById(connection, recordId);
        if (record == null) {
            throw new IllegalArgumentException("巡检记录不存在");
        }
        return record;
    }

    private RiskWorkOrder requireOrder(Connection connection, long workOrderId) {
        RiskWorkOrder order = workOrderDao.findById(connection, workOrderId);
        if (order == null) {
            throw new IllegalArgumentException("工单不存在");
        }
        return order;
    }

    private void ensureNoOpenDuplicate(Connection connection, long recordId, String riskType) {
        if (workOrderDao.existsOpenByRecordAndRisk(connection, recordId, riskType)) {
            throw new IllegalStateException("同一巡检记录和隐患类型下已存在未关闭工单");
        }
    }

    private void insertLog(Connection connection, long workOrderId, long operatorId, String action,
                           String fromStatus, String toStatus, String comment) {
        WorkOrderLog log = new WorkOrderLog();
        log.setWorkOrderId(workOrderId);
        log.setOperatorId(operatorId);
        log.setAction(action);
        log.setFromStatus(fromStatus);
        log.setToStatus(toStatus);
        log.setComment(comment);
        logDao.insert(connection, log);
    }

    private String normalizeRiskTypeCode(String riskType) {
        String value = requireText(riskType, "riskType cannot be empty");
        return value.toUpperCase();
    }

    private String requireEnabledRiskType(Connection connection, String riskType) {
        String value = normalizeRiskTypeCode(riskType);
        RiskType existing = riskTypeDao.findByCode(connection, value);
        if (existing == null || !Boolean.TRUE.equals(existing.getEnabled())) {
            throw new IllegalArgumentException("riskType is invalid or disabled");
        }
        return value;
    }

    private String normalizeRiskLevel(String riskLevel) {
        String value = requireText(riskLevel, "riskLevel cannot be empty");
        if (!RISK_LEVELS.contains(value)) {
            throw new IllegalArgumentException("riskLevel is invalid");
        }
        return value;
    }

    private String requireText(String value, String message) {
        String trimmed = TextUtils.trimToNull(value);
        if (trimmed == null) {
            throw new IllegalArgumentException(message);
        }
        return trimmed;
    }

    private void requireOrderVisible(UserSession operator, RiskWorkOrder order) {
        if ("ADMIN".equals(operator.getRole())) {
            return;
        }
        if (!operator.getUserId().equals(order.getHandlerId())) {
            throw new SecurityException("当前用户无权查看该工单");
        }
    }

    private void requireAdminOrHandler(UserSession operator) {
        if (!"ADMIN".equals(operator.getRole()) && !"HANDLER".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权执行该操作");
        }
    }

    private void requireAdmin(UserSession operator) {
        if (!"ADMIN".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权执行该操作");
        }
    }

    private void requireHandler(UserSession operator) {
        if (!"HANDLER".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权执行该操作");
        }
    }

    private String generateOrderNo() {
        int sequence = ORDER_SEQUENCE.updateAndGet(value -> value >= 999 ? 1 : value + 1);
        return "WO" + ORDER_FORMATTER.format(LocalDateTime.now()) + String.format("%03d", sequence);
    }
}
