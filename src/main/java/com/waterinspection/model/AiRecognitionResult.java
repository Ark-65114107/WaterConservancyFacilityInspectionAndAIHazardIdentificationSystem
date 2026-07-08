package com.waterinspection.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class AiRecognitionResult {
    private Long id;
    private Long recordId;
    private String riskType;
    private BigDecimal confidence;
    private String description;
    private String reviewStatus;
    private Long reviewUserId;
    private String reviewComment;
    private LocalDateTime recognizedAt;
    private LocalDateTime reviewedAt;
    private List<AiRecognitionCandidate> candidates = new ArrayList<>();

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getRecordId() {
        return recordId;
    }

    public void setRecordId(Long recordId) {
        this.recordId = recordId;
    }

    public String getRiskType() {
        return riskType;
    }

    public void setRiskType(String riskType) {
        this.riskType = riskType;
    }

    public BigDecimal getConfidence() {
        return confidence;
    }

    public void setConfidence(BigDecimal confidence) {
        this.confidence = confidence;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getReviewStatus() {
        return reviewStatus;
    }

    public void setReviewStatus(String reviewStatus) {
        this.reviewStatus = reviewStatus;
    }

    public Long getReviewUserId() {
        return reviewUserId;
    }

    public void setReviewUserId(Long reviewUserId) {
        this.reviewUserId = reviewUserId;
    }

    public String getReviewComment() {
        return reviewComment;
    }

    public void setReviewComment(String reviewComment) {
        this.reviewComment = reviewComment;
    }

    public LocalDateTime getRecognizedAt() {
        return recognizedAt;
    }

    public void setRecognizedAt(LocalDateTime recognizedAt) {
        this.recognizedAt = recognizedAt;
    }

    public LocalDateTime getReviewedAt() {
        return reviewedAt;
    }

    public void setReviewedAt(LocalDateTime reviewedAt) {
        this.reviewedAt = reviewedAt;
    }

    public List<AiRecognitionCandidate> getCandidates() {
        return candidates;
    }

    public void setCandidates(List<AiRecognitionCandidate> candidates) {
        this.candidates = candidates == null ? new ArrayList<>() : candidates;
    }
}
