package com.jobshare.servlet;

import com.jobshare.dao.ApplicationDAO;
import com.jobshare.model.Application;
import com.jobshare.model.ApplicationStatusHistory;
import com.jobshare.model.JobSeeker;
import com.jobshare.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/my-applications")
public class MyApplicationsServlet extends HttpServlet {

    private ApplicationDAO applicationDAO;

    @Override
    public void init() {
        applicationDAO = new ApplicationDAO();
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
        if (!(user instanceof JobSeeker)) {
            response.sendRedirect(request.getContextPath() + "/employer-dashboard");
            return;
        }

        List<Application> myApplications = applicationDAO.getApplicationsBySeeker(user.getUserId());
        Map<String, Integer> seekerStats = applicationDAO.getSeekerApplicationSummary(user.getUserId());
        List<ApplicationStatusHistory> statusHistory = applicationDAO.getHistoryBySeeker(user.getUserId());

        request.setAttribute("myApplications", myApplications);
        request.setAttribute("seekerStats", seekerStats);
        request.setAttribute("statusHistory", statusHistory);

        request.getRequestDispatcher("/my-applications.jsp")
                .forward(request, response);
    }
}
