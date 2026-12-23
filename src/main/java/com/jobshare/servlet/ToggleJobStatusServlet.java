package com.jobshare.servlet;

import com.jobshare.dao.JobDAO;
import com.jobshare.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/toggle-job-status")
public class ToggleJobStatusServlet extends HttpServlet {

    private JobDAO jobDAO;

    @Override
    public void init() {
        jobDAO = new JobDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request,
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

        try {
            int jobId = Integer.parseInt(request.getParameter("jobId"));
            String newStatus = request.getParameter("status");

            if (!"open".equals(newStatus) && !"closed".equals(newStatus)) {
                response.sendRedirect(request.getContextPath() + "/employer-dashboard?error=invalidStatus");
                return;
            }

            boolean updated = jobDAO.updateJobStatus(jobId, user.getUserId(), newStatus);
            if (updated) {
                response.sendRedirect(request.getContextPath() + "/employer-dashboard?statusUpdated=true");
            } else {
                response.sendRedirect(request.getContextPath() + "/employer-dashboard?error=statusUpdate");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/employer-dashboard?error=invalidStatus");
        }
    }
}
