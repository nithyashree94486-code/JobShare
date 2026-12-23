package com.jobshare.model;

import java.time.LocalDateTime;

/**
 * Represents a row in application_status_history, populated automatically
 * by the track_application_status AFTER UPDATE trigger.
 */
public class ApplicationStatusHistory {

    private int historyId;
    private int applicationId;
    private String jobTitle;
    private String seekerName;
    private String oldStatus;
    private String newStatus;
    private LocalDateTime changedAt;

    public ApplicationStatusHistory(int historyId, int applicationId,
            String jobTitle, String seekerName,
            String oldStatus, String newStatus, LocalDateTime changedAt) {
        this.historyId = historyId;
        this.applicationId = applicationId;
        this.jobTitle = jobTitle;
        this.seekerName = seekerName;
        this.oldStatus = oldStatus;
        this.newStatus = newStatus;
        this.changedAt = changedAt;
    }

    public int getHistoryId() {
        return historyId;
    }

    public int getApplicationId() {
        return applicationId;
    }

    public String getJobTitle() {
        return jobTitle;
    }

    public String getSeekerName() {
        return seekerName;
    }

    public String getOldStatus() {
        return oldStatus;
    }

    public String getNewStatus() {
        return newStatus;
    }

    public LocalDateTime getChangedAt() {
        return changedAt;
    }
}
