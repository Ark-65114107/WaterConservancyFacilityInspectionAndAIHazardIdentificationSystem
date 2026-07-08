package com.waterinspection.ai.dto;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class AiVisionResult {
    private String facilityType;
    private String facilityName;
    private BigDecimal facilityConfidence;
    private PrimaryRisk primaryRisk;
    private List<CandidateRisk> candidates = new ArrayList<>();
    private String reviewStatus;
    private String description;
    private Boolean needManualReview;

    public String getFacilityType() {
        return facilityType;
    }

    public void setFacilityType(String facilityType) {
        this.facilityType = facilityType;
    }

    public String getFacilityName() {
        return facilityName;
    }

    public void setFacilityName(String facilityName) {
        this.facilityName = facilityName;
    }

    public BigDecimal getFacilityConfidence() {
        return facilityConfidence;
    }

    public void setFacilityConfidence(BigDecimal facilityConfidence) {
        this.facilityConfidence = facilityConfidence;
    }

    public PrimaryRisk getPrimaryRisk() {
        return primaryRisk;
    }

    public void setPrimaryRisk(PrimaryRisk primaryRisk) {
        this.primaryRisk = primaryRisk;
    }

    public List<CandidateRisk> getCandidates() {
        return candidates;
    }

    public void setCandidates(List<CandidateRisk> candidates) {
        this.candidates = candidates == null ? new ArrayList<>() : candidates;
    }

    public String getReviewStatus() {
        return reviewStatus;
    }

    public void setReviewStatus(String reviewStatus) {
        this.reviewStatus = reviewStatus;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Boolean getNeedManualReview() {
        return needManualReview;
    }

    public void setNeedManualReview(Boolean needManualReview) {
        this.needManualReview = needManualReview;
    }
}
