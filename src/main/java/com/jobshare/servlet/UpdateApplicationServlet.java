
package com.jobshare.servlet;

import com.jobshare.dao.ApplicationDAO;
import com.jobshare.dao.JobDAO;
import com.jobshare.model.Application;
import com.jobshare.model.Job;
import com.jobshare.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/update-application")
public class UpdateApplicationServlet extends HttpServlet {

    private ApplicationDAO applicationDAO;
    private JobDAO jobDAO;

    @Override
    public void init() {
        applicationDAO = new ApplicationDAO();
        jobDAO = new JobDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Check whether user is logged in
        if (session == null ||
                !(session.getAttribute("loggedInUser") instanceof User)) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("loggedInUser");

        // Only employers can update applications
        if (!"employer".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {

            int applicationId = Integer.parseInt(
                    request.getParameter("applicationId"));

            int jobId = Integer.parseInt(
                    request.getParameter("jobId"));

            String status = request.getParameter("status");

            // Validate IDs
            if (applicationId <= 0 || jobId <= 0) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }

            // Validate application status
            if (!"accepted".equals(status)
                    && !"rejected".equals(status)) {

                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }

            // Check whether this job belongs to the employer
            List<Job> jobs = jobDAO.getJobsByEmployer(user.getUserId());

            boolean ownsJob = jobs.stream()
                    .anyMatch(job -> job.getJobId() == jobId);

            if (!ownsJob) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            // Check whether application belongs to this job
            List<Application> applications = applicationDAO.getApplicationsByJob(jobId);

            boolean validApplication = applications.stream()
                    .anyMatch(app -> app.getApplicationId() == applicationId);

            if (!validApplication) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            // Update application status via transactional stored procedure
            boolean updated = applicationDAO.updateApplicationStatus(
                    applicationId, user.getUserId(), status);

            if (updated) {

                response.sendRedirect(
                        request.getContextPath()
                                + "/view-applications?jobId="
                                + jobId + "&success=true");

            } else {

                response.sendRedirect(
                        request.getContextPath()
                                + "/view-applications?jobId="
                                + jobId + "&error=true");
            }

        } catch (NumberFormatException e) {

            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}
