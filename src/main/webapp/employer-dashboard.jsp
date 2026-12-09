
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.jobshare.model.User" %>
<%@ page import="com.jobshare.model.Employer" %>
<%@ page import="com.jobshare.model.Job" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (!(currentUser instanceof Employer)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Employer employer = (Employer) currentUser;

    List<Job> jobs = (List<Job>) request.getAttribute("jobs");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Employer Dashboard | JobShare</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/employer-dashboard" class="logo">
        Job<span>Share</span>
    </a>

    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/employer-dashboard">Dashboard</a>
        <a href="${pageContext.request.contextPath}/post-job.jsp">Post a Job</a>
        <a href="${pageContext.request.contextPath}/logout">Logout</a>
    </div>
</nav>

<div class="container">

    <div class="page-heading">
        <h1>Welcome, <%= employer.getName() %>!</h1>
        <p>Manage your job postings and applications from here.</p>
    </div>

    <% if ("true".equals(request.getParameter("success"))) { %>
        <div class="message message-success">
            Job posted successfully!
        </div>
    <% } %>

    <div class="card" style="margin-bottom:25px;">
        <h2><%= employer.getCompanyName() %></h2>
        <p style="color:#718096; margin-top:8px;">
            <%= employer.getCompanyDescription() == null
                    ? "Manage your company's job opportunities."
                    : employer.getCompanyDescription() %>
        </p>
    </div>

    <div class="row" style="justify-content:space-between; align-items:center; margin-bottom:20px;">
        <div>
            <h2>My Job Postings</h2>
            <p style="color:#718096; font-size:14px;">
                View and manage the jobs posted by your company.
            </p>
        </div>

        <a href="${pageContext.request.contextPath}/post-job.jsp"
           class="btn">
            + Post New Job
        </a>
    </div>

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

                    <p style="margin-top:12px;">
                        <strong>First Shift:</strong>
                        <%= job.getFirstShiftStart() %> -
                        <%= job.getFirstShiftEnd() %>
                    </p>

                    <p style="margin-top:6px;">
                        <strong>Second Shift:</strong>
                        <%= job.getSecondShiftStart() %> -
                        <%= job.getSecondShiftEnd() %>
                    </p>

                    <div style="margin:15px 0;">
                        <span class="status-badge">
                            <%= job.getStatus() %>
                        </span>
                    </div>

                    <a href="${pageContext.request.contextPath}/view-applications?jobId=<%= job.getJobId() %>"
                       class="btn">
                        View Applications
                    </a>

                </div>

            <% } %>

        <% } else { %>

            <div class="card">
                <h3>No jobs posted yet</h3>
                <p style="color:#718096; margin:10px 0 18px;">
                    Start by posting your first job opportunity.
                </p>

                <a href="${pageContext.request.contextPath}/post-job.jsp"
                   class="btn">
                    Post Your First Job
                </a>
            </div>

        <% } %>

    </div>

</div>

<footer class="footer">
    © 2026 JobShare. Find opportunities. Share shifts.
</footer>

</body>
</html>
