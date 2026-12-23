
package com.jobshare.servlet;

import com.jobshare.dao.ApplicationDAO;
import com.jobshare.dao.JobDAO;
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

@WebServlet("/jobs")
public class BrowseJobsServlet extends HttpServlet {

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

        String keyword = request.getParameter("q");
        String location = request.getParameter("location");

        List<Job> jobs;
        if ((keyword != null && !keyword.trim().isEmpty())
                || (location != null && !location.trim().isEmpty())) {
            jobs = jobDAO.searchOpenJobs(keyword, location);
        } else {
            jobs = jobDAO.getAllOpenJobs();
        }

        if (user instanceof JobSeeker seeker) {
            Map<Integer, String> appliedStatusMap = applicationDAO.getAppliedStatusMapBySeeker(seeker.getUserId());
            String recommendedShift = shiftMatchingService.getRecommendedShift(seeker.getPreferredShift());
            request.setAttribute("appliedStatusMap", appliedStatusMap);
            request.setAttribute("recommendedShift", recommendedShift);
        }

        request.setAttribute("jobs", jobs);
        request.setAttribute("searchQuery", keyword != null ? keyword.trim() : "");
        request.setAttribute("searchLocation", location != null ? location.trim() : "");

        request.getRequestDispatcher("/jobs.jsp")
                .forward(request, response);
    }
}