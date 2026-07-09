package com.waterinspection.model;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class RiskWorkOrder {
    private Long id;
    private String orderNo;
    private Long taskId;
    private String taskNo;
    private String facilityName;
    private Long recordId;
    private Long aiResultId;
    private String source;
    private String riskType;
    private String riskLevel;
    private String riskDescription;
    private String rectificationSuggestion;
    private Long manualCreatorId;
    private String manualCreatorName;
    private String confirmStatus;
    private Long confirmUserId;
    private String confirmUserName;
    private String confirmComment;
    private Long handlerId;
    private String handlerName;
    private String status;
    private String handleResult;
    private String handlePhotoPath;
    private String acceptanceResult;
    private String recordPhotoPath;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private LocalDateTime closedAt;
    private List<WorkOrderLog> logs = new ArrayList<>();

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getOrderNo() {
        return orderNo;
    }

    public void setOrderNo(String orderNo) {
        this.orderNo = orderNo;
    }

    public Long getTaskId() {
        return taskId;
    }

    public void setTaskId(Long taskId) {
        this.taskId = taskId;
    }

    public String getTaskNo() {
        return taskNo;
    }

    public void setTaskNo(String taskNo) {
        this.taskNo = taskNo;
    }

    public String getFacilityName() {
        return facilityName;
    }

    public void setFacilityName(String facilityName) {
        this.facilityName = facilityName;
    }

    public Long getRecordId() {
        return recordId;
    }

    public void setRecordId(Long recordId) {
        this.recordId = recordId;
    }

    public Long getAiResultId() {
        return aiResultId;
    }

    public void setAiResultId(Long aiResultId) {
        this.aiResultId = aiResultId;
    }

    public String getSource() {
        return source;
    }

    public void setSource(String source) {
        this.source = source;
    }

    public String getRiskType() {
        return riskType;
    }

    public void setRiskType(String riskType) {
        this.riskType = riskType;
    }

    public String getRiskLevel() {
        return riskLevel;
    }

    public void setRiskLevel(String riskLevel) {
        this.riskLevel = riskLevel;
    }

    public String getRiskDescription() {
        return riskDescription;
    }

    public void setRiskDescription(String riskDescription) {
        this.riskDescription = riskDescription;
    }

    public String getRectificationSuggestion() {
        return rectificationSuggestion;
    }

    public void setRectificationSuggestion(String rectificationSuggestion) {
        this.rectificationSuggestion = rectificationSuggestion;
    }

    public Long getManualCreatorId() {
        return manualCreatorId;
    }

    public void setManualCreatorId(Long manualCreatorId) {
        this.manualCreatorId = manualCreatorId;
    }

    public String getManualCreatorName() {
        return manualCreatorName;
    }

    public void setManualCreatorName(String manualCreatorName) {
        this.manualCreatorName = manualCreatorName;
    }

    public String getConfirmStatus() {
        return confirmStatus;
    }

    public void setConfirmStatus(String confirmStatus) {
        this.confirmStatus = confirmStatus;
    }

    public Long getConfirmUserId() {
        return confirmUserId;
    }

    public void setConfirmUserId(Long confirmUserId) {
        this.confirmUserId = confirmUserId;
    }

    public String getConfirmUserName() {
        return confirmUserName;
    }

    public void setConfirmUserName(String confirmUserName) {
        this.confirmUserName = confirmUserName;
    }

    public String getConfirmComment() {
        return confirmComment;
    }

    public void setConfirmComment(String confirmComment) {
        this.confirmComment = confirmComment;
    }

    public Long getHandlerId() {
        return handlerId;
    }

    public void setHandlerId(Long handlerId) {
        this.handlerId = handlerId;
    }

    public String getHandlerName() {
        return handlerName;
    }

    public void setHandlerName(String handlerName) {
        this.handlerName = handlerName;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getHandleResult() {
        return handleResult;
    }

    public void setHandleResult(String handleResult) {
        this.handleResult = handleResult;
    }

    public String getHandlePhotoPath() {
        return handlePhotoPath;
    }

    public void setHandlePhotoPath(String handlePhotoPath) {
        this.handlePhotoPath = handlePhotoPath;
    }

    public String getAcceptanceResult() {
        return acceptanceResult;
    }

    public void setAcceptanceResult(String acceptanceResult) {
        this.acceptanceResult = acceptanceResult;
    }

    public String getRecordPhotoPath() {
        return recordPhotoPath;
    }

    public void setRecordPhotoPath(String recordPhotoPath) {
        this.recordPhotoPath = recordPhotoPath;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    public LocalDateTime getClosedAt() {
        return closedAt;
    }

    public void setClosedAt(LocalDateTime closedAt) {
        this.closedAt = closedAt;
    }

    public List<WorkOrderLog> getLogs() {
        return logs;
    }

    public void setLogs(List<WorkOrderLog> logs) {
        this.logs = logs == null ? new ArrayList<>() : logs;
    }
}
