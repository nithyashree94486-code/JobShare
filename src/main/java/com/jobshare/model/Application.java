package com.jobshare.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class Application {

    private int applicationId;
    private int jobId;
    private int seekerId;
    private String applicationStatus;
    private LocalDateTime appliedAt;

    // Enriched relational fields populated from vw_application_details
    private String jobTitle;
    private String companyName;
    private String location;
    private BigDecimal salary;
    private String seekerName;
    private String seekerEmail;
    private String seekerSkills;
    private String seekerQualification;
    private String seekerPreferredShift;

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

    public String getJobTitle() {
        return jobTitle;
    }

    public void setJobTitle(String jobTitle) {
        this.jobTitle = jobTitle;
    }

    public String getCompanyName() {
        return companyName;
    }

    public void setCompanyName(String companyName) {
        this.companyName = companyName;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public BigDecimal getSalary() {
        return salary;
    }

    public void setSalary(BigDecimal salary) {
        this.salary = salary;
    }

    public String getSeekerName() {
        return seekerName;
    }

    public void setSeekerName(String seekerName) {
        this.seekerName = seekerName;
    }

    public String getSeekerEmail() {
        return seekerEmail;
    }

    public void setSeekerEmail(String seekerEmail) {
        this.seekerEmail = seekerEmail;
    }

    public String getSeekerSkills() {
        return seekerSkills;
    }

    public void setSeekerSkills(String seekerSkills) {
        this.seekerSkills = seekerSkills;
    }

    public String getSeekerQualification() {
        return seekerQualification;
    }

    public void setSeekerQualification(String seekerQualification) {
        this.seekerQualification = seekerQualification;
    }

    public String getSeekerPreferredShift() {
        return seekerPreferredShift;
    }

    public void setSeekerPreferredShift(String seekerPreferredShift) {
        this.seekerPreferredShift = seekerPreferredShift;
    }
}