package com.waterinspection.service;

import com.waterinspection.ai.AiClient;
import com.waterinspection.ai.AiRecognitionException;
import com.waterinspection.ai.QwenVlAiClient;
import com.waterinspection.ai.dto.AiVisionResult;
import com.waterinspection.ai.dto.CandidateRisk;
import com.waterinspection.ai.dto.PrimaryRisk;
import com.waterinspection.dao.AiRecognitionResultDao;
import com.waterinspection.db.JdbcUtils;
import com.waterinspection.dto.AiReviewResponse;
import com.waterinspection.dto.UserSession;
import com.waterinspection.model.AiRecognitionCandidate;
import com.waterinspection.model.AiRecognitionResult;
import com.waterinspection.model.InspectionRecord;
import com.waterinspection.model.RiskWorkOrder;
import com.waterinspection.util.TextUtils;

import javax.servlet.ServletContext;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Set;

public class AiRiskService {
    private static final Set<String> RISK_TYPES = Set.of(
            "CRACK", "RUST", "SEEPAGE", "DEFORMATION", "BLOCKAGE", "NORMAL", "OTHER"
    );
    private static final Set<String> REVIEW_STATUSES = Set.of(
            "AUTO_SUGGESTED", "PENDING_REVIEW", "CONFIRMED", "REJECTED", "NORMAL", "FAILED"
    );

    private final InspectionRecordService recordService = new InspectionRecordService();
    private final AiRecognitionResultDao aiDao = new AiRecognitionResultDao();
    private final AiClient aiClient = new QwenVlAiClient();
    private final WorkOrderService workOrderService = new WorkOrderService();

    public AiRecognitionResult recognize(UserSession operator, long recordId, boolean force, ServletContext servletContext) {
        InspectionRecord record = recordService.getRecord(operator, recordId);
        if (!force) {
            AiRecognitionResult existing = JdbcUtils.execute(connection -> aiDao.findLatestByRecordId(connection, recordId));
            if (existing != null) {
                return existing;
            }
        }
        Path imagePath = resolvePhotoPath(servletContext, record.getPhotoPath());
        try {
            AiVisionResult visionResult = aiClient.recognize(imagePath);
            return saveSuccess(recordId, visionResult);
        } catch (AiRecognitionException | IllegalStateException e) {
            return saveFailed(recordId, e.getMessage());
        }
    }

    public AiRecognitionResult findByRecord(UserSession operator, long recordId) {
        recordService.getRecord(operator, recordId);
        AiRecognitionResult result = JdbcUtils.execute(connection -> aiDao.findLatestByRecordId(connection, recordId));
        if (result == null) {
            throw new IllegalArgumentException("AI 识别结果不存在");
        }
        return result;
    }

    public AiReviewResponse review(
            UserSession operator,
            long aiResultId,
            String reviewStatus,
            String riskType,
            String riskLevel,
            String reviewComment,
            boolean createWorkOrder
    ) {
        requireAdmin(operator);
        String normalizedStatus = normalizeReviewStatus(reviewStatus);
        int updated = JdbcUtils.transaction(connection -> aiDao.review(
                connection,
                aiResultId,
                operator.getUserId(),
                normalizedStatus,
                reviewComment
        ));
        if (updated == 0) {
            throw new IllegalArgumentException("AI 识别结果不存在");
        }
        AiReviewResponse response = new AiReviewResponse();
        response.setAiResultId(aiResultId);
        response.setReviewStatus(normalizedStatus);
        if (createWorkOrder) {
            if (!"CONFIRMED".equals(normalizedStatus)) {
                throw new IllegalArgumentException("仅确认存在隐患的 AI 复核结果可以创建工单");
            }
            RiskWorkOrder order = workOrderService.createFromAiReview(
                    operator,
                    aiResultId,
                    riskType,
                    riskLevel,
                    null,
                    null,
                    reviewComment
            );
            response.setWorkOrderCreated(true);
            response.setWorkOrderId(order.getId());
            response.setSource(order.getSource());
        }
        return response;
    }

    private AiRecognitionResult saveSuccess(long recordId, AiVisionResult visionResult) {
        PrimaryRisk primaryRisk = visionResult.getPrimaryRisk();
        String riskType = normalizeRiskType(primaryRisk == null ? null : primaryRisk.getRiskType());
        BigDecimal confidence = normalizeConfidence(primaryRisk == null ? null : primaryRisk.getConfidence());
        String reviewStatus = normalizeReviewStatus(visionResult.getReviewStatus());
        String description = TextUtils.trimToNull(visionResult.getDescription());
        if (description == null && primaryRisk != null) {
            description = primaryRisk.getDescription();
        }

        AiRecognitionResult result = new AiRecognitionResult();
        result.setRecordId(recordId);
        result.setRiskType(riskType);
        result.setConfidence(confidence);
        result.setDescription(description);
        result.setReviewStatus(reviewStatus);

        long id = JdbcUtils.transaction(connection -> {
            long resultId = aiDao.insertResult(connection, result);
            List<CandidateRisk> candidates = visionResult.getCandidates();
            if (candidates == null || candidates.isEmpty()) {
                insertPrimaryCandidate(connection, resultId, primaryRisk, riskType, confidence);
            } else {
                for (int i = 0; i < candidates.size(); i++) {
                    CandidateRisk candidate = candidates.get(i);
                    AiRecognitionCandidate entity = new AiRecognitionCandidate();
                    entity.setAiResultId(resultId);
                    entity.setRiskType(normalizeRiskType(candidate.getRiskType()));
                    entity.setConfidence(normalizeConfidence(candidate.getConfidence()));
                    entity.setDescription(candidate.getDescription());
                    entity.setSortOrder(candidate.getSortOrder() == null ? i + 1 : candidate.getSortOrder());
                    aiDao.insertCandidate(connection, entity);
                }
            }
            return resultId;
        });
        return JdbcUtils.execute(connection -> aiDao.findById(connection, id));
    }

    private AiRecognitionResult saveFailed(long recordId, String message) {
        AiRecognitionResult result = new AiRecognitionResult();
        result.setRecordId(recordId);
        result.setRiskType("OTHER");
        result.setConfidence(BigDecimal.ZERO);
        result.setDescription("AI 识别失败：" + message);
        result.setReviewStatus("FAILED");
        long id = JdbcUtils.transaction(connection -> {
            long resultId = aiDao.insertResult(connection, result);
            AiRecognitionCandidate candidate = new AiRecognitionCandidate();
            candidate.setAiResultId(resultId);
            candidate.setRiskType("OTHER");
            candidate.setConfidence(BigDecimal.ZERO);
            candidate.setDescription(result.getDescription());
            candidate.setSortOrder(1);
            aiDao.insertCandidate(connection, candidate);
            return resultId;
        });
        return JdbcUtils.execute(connection -> aiDao.findById(connection, id));
    }

    private void insertPrimaryCandidate(
            java.sql.Connection connection,
            long resultId,
            PrimaryRisk primaryRisk,
            String riskType,
            BigDecimal confidence
    ) {
        AiRecognitionCandidate candidate = new AiRecognitionCandidate();
        candidate.setAiResultId(resultId);
        candidate.setRiskType(riskType);
        candidate.setConfidence(confidence);
        candidate.setDescription(primaryRisk == null ? null : primaryRisk.getDescription());
        candidate.setSortOrder(1);
        aiDao.insertCandidate(connection, candidate);
    }

    private Path resolvePhotoPath(ServletContext servletContext, String photoPath) {
        if (photoPath == null || photoPath.isBlank()) {
            throw new IllegalStateException("巡检照片路径为空");
        }
        String relativePath = photoPath.startsWith("/uploads/")
                ? photoPath.substring("/uploads/".length())
                : photoPath;
        String uploadDir = System.getenv("UPLOAD_DIR");
        Path path;
        if (uploadDir != null && !uploadDir.isBlank()) {
            path = Path.of(uploadDir).resolve(relativePath);
        } else {
            String realPath = servletContext.getRealPath(photoPath);
            path = realPath == null ? Path.of(photoPath) : Path.of(realPath);
        }
        if (!Files.exists(path)) {
            throw new IllegalStateException("巡检照片文件不存在：" + photoPath);
        }
        return path;
    }

    private String normalizeRiskType(String riskType) {
        if (riskType == null || !RISK_TYPES.contains(riskType)) {
            return "OTHER";
        }
        return riskType;
    }

    private String normalizeReviewStatus(String reviewStatus) {
        if (reviewStatus == null || !REVIEW_STATUSES.contains(reviewStatus)) {
            return "PENDING_REVIEW";
        }
        return reviewStatus;
    }

    private BigDecimal normalizeConfidence(BigDecimal confidence) {
        if (confidence == null) {
            return BigDecimal.ZERO;
        }
        if (confidence.compareTo(BigDecimal.ZERO) < 0) {
            return BigDecimal.ZERO;
        }
        if (confidence.compareTo(BigDecimal.ONE) > 0) {
            return BigDecimal.ONE;
        }
        return confidence;
    }

    private void requireAdmin(UserSession operator) {
        if (!"ADMIN".equals(operator.getRole())) {
            throw new SecurityException("当前用户无权执行该操作");
        }
    }
}
