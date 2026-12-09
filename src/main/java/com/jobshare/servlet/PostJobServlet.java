
package com.jobshare.servlet;

import com.jobshare.dao.JobDAO;
import com.jobshare.model.Job;
import com.jobshare.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;

@WebServlet("/post-job")
public class PostJobServlet extends HttpServlet {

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
                !(session.getAttribute("loggedInUser") instanceof User) ||
                !"employer".equals(
                        ((User) session.getAttribute("loggedInUser")).getRole())) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User employer = (User) session.getAttribute("loggedInUser");

        try {
            String jobTitle = request.getParameter("jobTitle");
            String jobDescription = request.getParameter("jobDescription");
            String location = request.getParameter("location");
            String salaryInput = request.getParameter("salary");

            String firstStartInput = request.getParameter("firstShiftStart");
            String firstEndInput = request.getParameter("firstShiftEnd");
            String secondStartInput = request.getParameter("secondShiftStart");
            String secondEndInput = request.getParameter("secondShiftEnd");

            // Validate required fields
            if (isEmpty(jobTitle) || isEmpty(jobDescription)
                    || isEmpty(location) || isEmpty(salaryInput)
                    || isEmpty(firstStartInput) || isEmpty(firstEndInput)
                    || isEmpty(secondStartInput) || isEmpty(secondEndInput)) {

                response.sendRedirect(
                        request.getContextPath() + "/post-job.jsp?error=empty");
                return;
            }

            jobTitle = jobTitle.trim();
            jobDescription = jobDescription.trim();
            location = location.trim();

            // Validate salary
            BigDecimal salary = new BigDecimal(salaryInput.trim());

            if (salary.compareTo(BigDecimal.ZERO) <= 0
                    || salary.scale() > 2
                    || salary.precision() > 10) {

                response.sendRedirect(
                        request.getContextPath() + "/post-job.jsp?error=salary");
                return;
            }

            // Parse shift timings
            LocalTime firstStart = LocalTime.parse(firstStartInput);
            LocalTime firstEnd = LocalTime.parse(firstEndInput);
            LocalTime secondStart = LocalTime.parse(secondStartInput);
            LocalTime secondEnd = LocalTime.parse(secondEndInput);

            // Validate shift timings
            if (!firstEnd.isAfter(firstStart)
                    || !secondEnd.isAfter(secondStart)) {

                response.sendRedirect(
                        request.getContextPath() + "/post-job.jsp?error=time");
                return;
            }

            Job job = new Job(
                    0,
                    employer.getUserId(),
                    jobTitle,
                    jobDescription,
                    location,
                    salary,
                    firstStart,
                    firstEnd,
                    secondStart,
                    secondEnd,
                    "open");

            if (jobDAO.addJob(job)) {

                response.sendRedirect(
                        request.getContextPath() + "/employer-dashboard?posted=true");

            } else {

                response.sendRedirect(
                        request.getContextPath() + "/post-job.jsp?error=true");
            }

        } catch (NumberFormatException e) {

            response.sendRedirect(
                    request.getContextPath() + "/post-job.jsp?error=salary");

        } catch (DateTimeParseException e) {

            response.sendRedirect(
                    request.getContextPath() + "/post-job.jsp?error=time");

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath() + "/post-job.jsp?error=true");
        }
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}
