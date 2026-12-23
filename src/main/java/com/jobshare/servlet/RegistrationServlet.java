
package com.jobshare.servlet;

import com.jobshare.dao.RegistrationDAO;
import com.jobshare.model.Employer;
import com.jobshare.model.JobSeeker;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/register")
public class RegistrationServlet extends HttpServlet {

    private RegistrationDAO registrationDAO;

    @Override
    public void init() {
        registrationDAO = new RegistrationDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        // Validate common fields
        if (isEmpty(name) || isEmpty(email)
                || isEmpty(password) || isEmpty(role)) {

            response.sendRedirect(
                    request.getContextPath() + "/register.jsp?error=empty");
            return;
        }

        name = name.trim();
        email = email.trim().toLowerCase();
        role = role.trim().toLowerCase();

        // Validate email format
        if (!email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {

            response.sendRedirect(
                    request.getContextPath() + "/register.jsp?error=email");
            return;
        }

        // Validate password length
        if (password.length() < 8) {

            response.sendRedirect(
                    request.getContextPath() + "/register.jsp?error=password");
            return;
        }

        // Prevent duplicate email before starting registration transaction
        if (registrationDAO.emailExists(email)) {

            response.sendRedirect(
                    request.getContextPath() + "/register.jsp?error=duplicate");
            return;
        }

        boolean registered = false;

        if ("employer".equals(role)) {

            String companyName = request.getParameter("companyName");
            String companyDescription = request.getParameter("companyDescription");
            String contactNumber = request.getParameter("contactNumber");
            String cleanedContact = contactNumber == null ? "" : contactNumber.trim();

            if (isEmpty(companyName) || isEmpty(cleanedContact)
                    || !cleanedContact.matches("[0-9]{10,15}")) {

                response.sendRedirect(
                        request.getContextPath() + "/register.jsp?error=company");
                return;
            }

            Employer employer = new Employer(
                    0, name, email, password,
                    companyName.trim(),
                    companyDescription == null ? "" : companyDescription.trim(),
                    cleanedContact);

            registered = registrationDAO.registerEmployer(employer);

        } else if ("seeker".equals(role)) {

            String skills = request.getParameter("skills");
            String qualification = request.getParameter("qualification");
            String preferredShift = request.getParameter("preferredShift");

            if (isEmpty(skills) || isEmpty(qualification)
                    || !("first".equals(preferredShift)
                            || "second".equals(preferredShift)
                            || "either".equals(preferredShift))) {

                response.sendRedirect(
                        request.getContextPath() + "/register.jsp?error=profile");
                return;
            }

            JobSeeker seeker = new JobSeeker(
                    0, name, email, password,
                    skills.trim(), qualification.trim(), preferredShift);

            registered = registrationDAO.registerJobSeeker(seeker);

        } else {

            response.sendRedirect(
                    request.getContextPath() + "/register.jsp?error=role");
            return;
        }

        if (registered) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp?registered=true");

        } else {

            response.sendRedirect(
                    request.getContextPath() + "/register.jsp?error=true");
        }
    }

    // Checks whether a string is null or empty
    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}
