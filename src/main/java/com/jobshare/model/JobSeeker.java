
package com.jobshare.model;

public class JobSeeker extends User {

    private String skills;
    private String qualification;
    private String preferredShift;

    public JobSeeker(int userId, String name, String email,
            String password, String skills,
            String qualification, String preferredShift) {

        super(userId, name, email, password, "seeker");

        this.skills = skills;
        this.qualification = qualification;
        this.preferredShift = preferredShift;
    }

    public String getSkills() {
        return skills;
    }

    public String getQualification() {
        return qualification;
    }

    public String getPreferredShift() {
        return preferredShift;
    }

    public void setSkills(String skills) {
        this.skills = skills;
    }

    public void setQualification(String qualification) {
        this.qualification = qualification;
    }

    public void setPreferredShift(String preferredShift) {
        this.preferredShift = preferredShift;
    }

    @Override
    public String getDashboardPath() {
        return "seeker-dashboard";
    }
}
