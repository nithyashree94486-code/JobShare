package com.jobshare.servlet;

import com.jobshare.dao.ApplicationDAO;
import com.jobshare.dao.JobDAO;
import com.jobshare.model.Application;
import com.jobshare.model.ApplicationStatusHistory;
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

@WebServlet("/view-applications")
public class ViewApplicationsServlet extends HttpServlet {

    private ApplicationDAO applicationDAO;
    private JobDAO jobDAO;

    @Override
    public void init() {
        applicationDAO = new ApplicationDAO();
        jobDAO = new JobDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
                !(session.getAttribute("loggedInUser") instanceof User)) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("loggedInUser");

        if (!"employer".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/jobs");
            return;
        }

        try {
            int jobId = Integer.parseInt(request.getParameter("jobId"));

            List<Job> employerJobs = jobDAO.getJobsByEmployer(user.getUserId());

            boolean ownsJob = employerJobs.stream()
                    .anyMatch(job -> job.getJobId() == jobId);

            if (!ownsJob) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            List<Application> applications = applicationDAO.getApplicationsByJob(jobId);
            List<ApplicationStatusHistory> statusHistory = applicationDAO.getHistoryByJob(jobId);
            Job job = jobDAO.getJobById(jobId);

            request.setAttribute("applications", applications);
            request.setAttribute("statusHistory", statusHistory);
            request.setAttribute("job", job);
            request.setAttribute("jobId", jobId);

            request.getRequestDispatcher("/applications.jsp")
                    .forward(request, response);

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}