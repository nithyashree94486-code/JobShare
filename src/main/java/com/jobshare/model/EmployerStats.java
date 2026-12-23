package com.jobshare.model;

import java.math.BigDecimal;

/**
 * Aggregate summary statistics for an employer from vw_employer_job_summary.
 */
public class EmployerStats {

    private int totalJobs;
    private int openJobs;
    private BigDecimal avgSalary;
    private int totalApplications;
    private int pendingCount;
    private int acceptedCount;
    private int rejectedCount;

    public EmployerStats(int totalJobs, int openJobs, BigDecimal avgSalary,
            int totalApplications, int pendingCount,
            int acceptedCount, int rejectedCount) {
        this.totalJobs = totalJobs;
        this.openJobs = openJobs;
        this.avgSalary = avgSalary;
        this.totalApplications = totalApplications;
        this.pendingCount = pendingCount;
        this.acceptedCount = acceptedCount;
        this.rejectedCount = rejectedCount;
    }

    public int getTotalJobs() {
        return totalJobs;
    }

    public int getOpenJobs() {
        return openJobs;
    }

    public BigDecimal getAvgSalary() {
        return avgSalary;
    }

    public int getTotalApplications() {
        return totalApplications;
    }

    public int getPendingCount() {
        return pendingCount;
    }

    public int getAcceptedCount() {
        return acceptedCount;
    }

    public int getRejectedCount() {
        return rejectedCount;
    }
}
