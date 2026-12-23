package com.jobshare.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.LocalTime;

public class Job {

    private int jobId;
    private int employerId;
    private String jobTitle;
    private String jobDescription;
    private String location;
    private BigDecimal salary;
    private LocalTime firstShiftStart;
    private LocalTime firstShiftEnd;
    private LocalTime secondShiftStart;
    private LocalTime secondShiftEnd;
    private String status;

    // Enriched fields populated from JOINs / views
    private String companyName;
    private String employerName;
    private int applicantCount;
    private LocalDateTime postedAt;

    public Job(int jobId, int employerId, String jobTitle,
            String jobDescription, String location,
            BigDecimal salary, LocalTime firstShiftStart,
            LocalTime firstShiftEnd, LocalTime secondShiftStart,
            LocalTime secondShiftEnd, String status) {

        this.jobId = jobId;
        this.employerId = employerId;
        this.jobTitle = jobTitle;
        this.jobDescription = jobDescription;
        this.location = location;
        this.salary = salary;
        this.firstShiftStart = firstShiftStart;
        this.firstShiftEnd = firstShiftEnd;
        this.secondShiftStart = secondShiftStart;
        this.secondShiftEnd = secondShiftEnd;
        this.status = status;
    }

    public int getJobId() {
        return jobId;
    }

    public int getEmployerId() {
        return employerId;
    }

    public String getJobTitle() {
        return jobTitle;
    }

    public String getJobDescription() {
        return jobDescription;
    }

    public String getLocation() {
        return location;
    }

    public BigDecimal getSalary() {
        return salary;
    }

    public LocalTime getFirstShiftStart() {
        return firstShiftStart;
    }

    public LocalTime getFirstShiftEnd() {
        return firstShiftEnd;
    }

    public LocalTime getSecondShiftStart() {
        return secondShiftStart;
    }

    public LocalTime getSecondShiftEnd() {
        return secondShiftEnd;
    }

    public String getStatus() {
        return status;
    }

    public void setJobTitle(String jobTitle) {
        this.jobTitle = jobTitle;
    }

    public void setJobDescription(String jobDescription) {
        this.jobDescription = jobDescription;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public void setSalary(BigDecimal salary) {
        this.salary = salary;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getCompanyName() {
        return companyName;
    }

    public void setCompanyName(String companyName) {
        this.companyName = companyName;
    }

    public String getEmployerName() {
        return employerName;
    }

    public void setEmployerName(String employerName) {
        this.employerName = employerName;
    }

    public int getApplicantCount() {
        return applicantCount;
    }

    public void setApplicantCount(int applicantCount) {
        this.applicantCount = applicantCount;
    }

    public LocalDateTime getPostedAt() {
        return postedAt;
    }

    public void setPostedAt(LocalDateTime postedAt) {
        this.postedAt = postedAt;
    }
}