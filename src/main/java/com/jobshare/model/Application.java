package com.jobshare.model;

import java.time.LocalDateTime;

public class Application {

    private int applicationId;
    private int jobId;
    private int seekerId;
    private String applicationStatus;
    private LocalDateTime appliedAt;

    public Application(int applicationId, int jobId, int seekerId,
            String applicationStatus, LocalDateTime appliedAt) {

        this.applicationId = applicationId;
        this.jobId = jobId;
        this.seekerId = seekerId;
        this.applicationStatus = applicationStatus;
        this.appliedAt = appliedAt;
    }

    public int getApplicationId() {
        return applicationId;
    }

    public int getJobId() {
        return jobId;
    }

    public int getSeekerId() {
        return seekerId;
    }

    public String getApplicationStatus() {
        return applicationStatus;
    }

    public LocalDateTime getAppliedAt() {
        return appliedAt;
    }

    public void setApplicationStatus(String applicationStatus) {
        this.applicationStatus = applicationStatus;
    }
}