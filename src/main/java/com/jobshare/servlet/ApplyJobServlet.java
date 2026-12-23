
package com.jobshare.servlet;

import com.jobshare.dao.ApplicationDAO;
import com.jobshare.model.User;
import com.jobshare.service.ApplicationNotificationTask;
import com.jobshare.exception.DuplicateApplicationException;
import com.jobshare.exception.DatabaseOperationException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/apply-job")
public class ApplyJobServlet extends HttpServlet {

    private ApplicationDAO applicationDAO;

    @Override
    public void init() {
        applicationDAO = new ApplicationDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Check login
        if (session == null ||
                !(session.getAttribute("loggedInUser") instanceof User)) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("loggedInUser");

        // Only job seekers can apply
        if (!"seeker".equals(user.getRole())) {

            response.sendRedirect(request.getContextPath() + "/jobs");
            return;
        }

        // Validate job ID
        String jobIdInput = request.getParameter("jobId");
        String source = request.getParameter("source");
        String baseTarget = "dashboard".equals(source) ? "/seeker-dashboard" : "/jobs";

        if (jobIdInput == null || jobIdInput.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath() + baseTarget + "?applyError=true");
            return;
        }

        try {

            int jobId = Integer.parseInt(jobIdInput.trim());

            if (jobId <= 0) {

                response.sendRedirect(
                        request.getContextPath() + baseTarget + "?applyError=true");
                return;
            }

            boolean applied = applicationDAO.applyForJob(
                    jobId, user.getUserId());

            if (applied) {

                // Start background notification thread
                ApplicationNotificationTask task = new ApplicationNotificationTask(
                        jobId, user.getName());

                Thread notificationThread = new Thread(task);
                notificationThread.start();

                response.sendRedirect(
                        request.getContextPath() + baseTarget + "?applied=true");

            } else {

                response.sendRedirect(
                        request.getContextPath() + baseTarget + "?applyError=true");
            }

        } catch (DuplicateApplicationException e) {

            response.sendRedirect(
                    request.getContextPath() + baseTarget + "?duplicate=true");

        } catch (DatabaseOperationException e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath() + baseTarget + "?applyError=true");

        } catch (NumberFormatException e) {

            response.sendRedirect(
                    request.getContextPath() + baseTarget + "?applyError=true");
        }
    }
}
