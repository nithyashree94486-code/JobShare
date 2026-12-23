package com.jobshare.servlet;

import com.jobshare.dao.JobDAO;
import com.jobshare.model.EmployerStats;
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

@WebServlet("/employer-dashboard")
public class EmployerDashboardServlet extends HttpServlet {

    private JobDAO jobDAO;

    @Override
    public void init() {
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
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        List<Job> jobs = jobDAO.getJobsByEmployer(user.getUserId());
        EmployerStats stats = jobDAO.getEmployerStats(user.getUserId());

        request.setAttribute("jobs", jobs);
        request.setAttribute("employerStats", stats);

        request.getRequestDispatcher("/employer-dashboard.jsp")
                .forward(request, response);
    }
}
