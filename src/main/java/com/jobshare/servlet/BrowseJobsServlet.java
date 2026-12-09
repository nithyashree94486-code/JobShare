
package com.jobshare.servlet;

import com.jobshare.dao.JobDAO;
import com.jobshare.model.Job;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/jobs")
public class BrowseJobsServlet extends HttpServlet {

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
                session.getAttribute("loggedInUser") == null) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Job> jobs = jobDAO.getAllOpenJobs();

        request.setAttribute("jobs", jobs);

        request.getRequestDispatcher("/jobs.jsp")
                .forward(request, response);
    }
}