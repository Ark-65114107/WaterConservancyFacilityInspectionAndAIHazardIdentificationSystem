package com.waterinspection.dto;

public class DashboardSummary {
    private long pendingAcceptTasks;
    private long todayInspectionTasks;
    private long pendingAiReviews;
    private long pendingWorkOrders;
    private long processingWorkOrders;
    private long pendingAcceptanceWorkOrders;
    private String currentDate;
    private String systemStatus;

    public long getPendingAcceptTasks() {
        return pendingAcceptTasks;
    }

    public void setPendingAcceptTasks(long pendingAcceptTasks) {
        this.pendingAcceptTasks = pendingAcceptTasks;
    }

    public long getTodayInspectionTasks() {
        return todayInspectionTasks;
    }

    public void setTodayInspectionTasks(long todayInspectionTasks) {
        this.todayInspectionTasks = todayInspectionTasks;
    }

    public long getPendingAiReviews() {
        return pendingAiReviews;
    }

    public void setPendingAiReviews(long pendingAiReviews) {
        this.pendingAiReviews = pendingAiReviews;
    }

    public long getPendingWorkOrders() {
        return pendingWorkOrders;
    }

    public void setPendingWorkOrders(long pendingWorkOrders) {
        this.pendingWorkOrders = pendingWorkOrders;
    }

    public long getProcessingWorkOrders() {
        return processingWorkOrders;
    }

    public void setProcessingWorkOrders(long processingWorkOrders) {
        this.processingWorkOrders = processingWorkOrders;
    }

    public long getPendingAcceptanceWorkOrders() {
        return pendingAcceptanceWorkOrders;
    }

    public void setPendingAcceptanceWorkOrders(long pendingAcceptanceWorkOrders) {
        this.pendingAcceptanceWorkOrders = pendingAcceptanceWorkOrders;
    }

    public String getCurrentDate() {
        return currentDate;
    }

    public void setCurrentDate(String currentDate) {
        this.currentDate = currentDate;
    }

    public String getSystemStatus() {
        return systemStatus;
    }

    public void setSystemStatus(String systemStatus) {
        this.systemStatus = systemStatus;
    }
}
