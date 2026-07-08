package com.waterinspection.dto;

public class AiReviewResponse {
    private Long aiResultId;
    private String reviewStatus;
    private boolean workOrderCreated;
    private Long workOrderId;
    private String source;

    public Long getAiResultId() {
        return aiResultId;
    }

    public void setAiResultId(Long aiResultId) {
        this.aiResultId = aiResultId;
    }

    public String getReviewStatus() {
        return reviewStatus;
    }

    public void setReviewStatus(String reviewStatus) {
        this.reviewStatus = reviewStatus;
    }

    public boolean isWorkOrderCreated() {
        return workOrderCreated;
    }

    public void setWorkOrderCreated(boolean workOrderCreated) {
        this.workOrderCreated = workOrderCreated;
    }

    public Long getWorkOrderId() {
        return workOrderId;
    }

    public void setWorkOrderId(Long workOrderId) {
        this.workOrderId = workOrderId;
    }

    public String getSource() {
        return source;
    }

    public void setSource(String source) {
        this.source = source;
    }
}
