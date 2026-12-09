
package com.jobshare.model;

public class Employer extends User {

    private String companyName;
    private String companyDescription;
    private String contactNumber;

    public Employer(int userId, String name, String email,
            String password, String companyName,
            String companyDescription, String contactNumber) {

        super(userId, name, email, password, "employer");

        this.companyName = companyName;
        this.companyDescription = companyDescription;
        this.contactNumber = contactNumber;
    }

    public String getCompanyName() {
        return companyName;
    }

    public String getCompanyDescription() {
        return companyDescription;
    }

    public String getContactNumber() {
        return contactNumber;
    }

    public void setCompanyName(String companyName) {
        this.companyName = companyName;
    }

    public void setCompanyDescription(String companyDescription) {
        this.companyDescription = companyDescription;
    }

    public void setContactNumber(String contactNumber) {
        this.contactNumber = contactNumber;
    }

    @Override
    public String getDashboardPath() {
        return "employer-dashboard";
    }
}
