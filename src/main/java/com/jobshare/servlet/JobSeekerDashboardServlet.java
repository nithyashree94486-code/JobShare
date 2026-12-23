
package com.jobshare.servlet;

import com.jobshare.dao.ApplicationDAO;
import com.jobshare.dao.JobDAO;
import com.jobshare.model.Application;
import com.jobshare.model.ApplicationStatusHistory;
import com.jobshare.model.Job;
import com.jobshare.model.JobSeeker;
import com.jobshare.model.User;
import com.jobshare.service.ShiftMatchingService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/seeker-dashboard")
public class JobSeekerDashboardServlet extends HttpServlet {

    private JobDAO jobDAO;
    private ApplicationDAO applicationDAO;
    private ShiftMatchingService shiftMatchingService;

    @Override
    public void init() {
        jobDAO = new JobDAO();
        applicationDAO = new ApplicationDAO();
        shiftMatchingService = new ShiftMatchingService();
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

        if (!"seeker".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        JobSeeker seeker = (JobSeeker) user;

        List<Job> jobs = jobDAO.getAllOpenJobs();
        List<Job> unappliedJobs = jobDAO.getRecommendedUnappliedJobs(seeker.getUserId());
        Map<Integer, String> appliedStatusMap = applicationDAO.getAppliedStatusMapBySeeker(seeker.getUserId());
        List<Application> myApplications = applicationDAO.getApplicationsBySeeker(seeker.getUserId());
        Map<String, Integer> seekerStats = applicationDAO.getSeekerApplicationSummary(seeker.getUserId());
        List<ApplicationStatusHistory> statusHistory = applicationDAO.getHistoryBySeeker(seeker.getUserId());

        String recommendedShift = shiftMatchingService.getRecommendedShift(
                seeker.getPreferredShift());

        request.setAttribute("jobs", jobs);
        request.setAttribute("unappliedJobs", unappliedJobs);
        request.setAttribute("appliedStatusMap", appliedStatusMap);
        request.setAttribute("myApplications", myApplications);
        request.setAttribute("seekerStats", seekerStats);
        request.setAttribute("statusHistory", statusHistory);
        request.setAttribute("recommendedShift", recommendedShift);

        request.getRequestDispatcher("/seeker-dashboard.jsp")
                .forward(request, response);
    }
}
