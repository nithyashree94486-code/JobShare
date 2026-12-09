
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.jobshare.model.User" %>
<%@ page import="com.jobshare.model.JobSeeker" %>
<%@ page import="com.jobshare.model.Job" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (!(currentUser instanceof JobSeeker)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    List<Job> jobs = (List<Job>) request.getAttribute("jobs");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Browse Jobs | JobShare</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/seeker-dashboard" class="logo">
        Job<span>Share</span>
    </a>

    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/seeker-dashboard">Dashboard</a>
        <a href="${pageContext.request.contextPath}/jobs">Browse Jobs</a>
        <a href="${pageContext.request.contextPath}/logout">Logout</a>
    </div>
</nav>

<div class="container">

    <div class="page-heading">
        <h1>Browse Jobs</h1>
        <p>Find suitable job opportunities with flexible shift options.</p>
    </div>

    <% if ("true".equals(request.getParameter("applied"))) { %>
        <div class="message message-success">
            Your application has been submitted successfully!
        </div>
    <% } %>

    <% if ("true".equals(request.getParameter("duplicate"))) { %>
        <div class="message message-error">
            You have already applied for this job!
        </div>
    <% } %>

    <% if ("true".equals(request.getParameter("applyError"))) { %>
        <div class="message message-error">
            Something went wrong. Your application could not be submitted. Please try again.
        </div>
    <% } %>

    <div class="job-grid">

        <% if (jobs != null && !jobs.isEmpty()) { %>

            <% for (Job job : jobs) { %>

                <div class="card job-card">

                    <h3><%= job.getJobTitle() %></h3>

                    <p style="color:#718096; margin:8px 0;">
                        <%= job.getLocation() %>
                    </p>

                    <div class="job-salary">
                        ₹<%= job.getSalary() %>
                    </div>

                    <div style="margin-top:18px;">
                        <strong>First Shift</strong>
                        <p>
                            <%= job.getFirstShiftStart() %> -
                            <%= job.getFirstShiftEnd() %>
                        </p>
                    </div>

                    <div style="margin-top:12px;">
                        <strong>Second Shift</strong>
                        <p>
                            <%= job.getSecondShiftStart() %> -
                            <%= job.getSecondShiftEnd() %>
                        </p>
                    </div>

                    <p style="color:#718096; margin-top:15px;">
                        <%= job.getJobDescription() %>
                    </p>

                    <form action="${pageContext.request.contextPath}/apply-job"
                          method="post" style="margin-top:18px;">

                        <input type="hidden" name="jobId"
                               value="<%= job.getJobId() %>">

                        <button type="submit" class="btn btn-full">
                            Apply Now
                        </button>

                    </form>

                </div>

            <% } %>

        <% } else { %>

            <div class="card">
                <h3>No jobs found</h3>
                <p style="color:#718096; margin-top:8px;">
                    There are currently no open job opportunities.
                </p>
            </div>

        <% } %>

    </div>

</div>

<footer class="footer">
    © 2026 JobShare. Find opportunities. Share shifts.
</footer>

</body>
</html>
