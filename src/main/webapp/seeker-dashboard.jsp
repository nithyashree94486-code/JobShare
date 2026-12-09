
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

    JobSeeker seeker = (JobSeeker) currentUser;

    List<Job> jobs = (List<Job>) request.getAttribute("jobs");

        String recommendedShift =
        (String) request.getAttribute("recommendedShift");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Job Seeker Dashboard | JobShare</title>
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
        <h1>Welcome, <%= seeker.getName() %>!</h1>
        <p>Discover opportunities that match your skills and preferred working shift.</p>
    </div>

    <div class="card" style="margin-bottom:25px;">
        <h2>Your Profile</h2>

        <p style="margin-top:12px;">
            <strong>Qualification:</strong>
            <%= seeker.getQualification() %>
        </p>

        <p style="margin-top:8px;">
            <strong>Skills:</strong>
            <%= seeker.getSkills() %>
        </p>

        <p style="margin-top:8px;">
           <strong>Preferred Shift:</strong>
           <%= seeker.getPreferredShift() %>
        

           <p style="margin-top:8px;">
                <strong>Recommended Shift:</strong>
                <span style="color:#2563eb; font-weight:bold;">
                    <%= recommendedShift %>
                </span>
           </p>
            



        </p>
    </div>

    <div class="page-heading">
        <h2>Available Job Opportunities</h2>
        <p>Explore jobs with first and second shift options.</p>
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

                    <p style="margin-top:15px;">
                        <strong>First Shift</strong>

                        <% if ("First Shift".equals(recommendedShift)
                                || "Both Shifts".equals(recommendedShift)) { %>
                            <span style="color:green; font-weight:bold;">
                                (Recommended)
                            </span>
                        <% } %>
                    </p>

                    <p>
                        <%= job.getFirstShiftStart() %> -
                        <%= job.getFirstShiftEnd() %>
                    </p>

                    <p style="margin-top:12px;">
                        <strong>Second Shift</strong>

                        <% if ("Second Shift".equals(recommendedShift)
                                || "Both Shifts".equals(recommendedShift)) { %>
                            <span style="color:green; font-weight:bold;">
                                (Recommended)
                            </span>
                        <% } %>
                    </p>

                    <p>
                        <%= job.getSecondShiftStart() %> -
                        <%= job.getSecondShiftEnd() %>
                    </p>

                    <p style="color:#718096; margin-top:15px;">
                        <%= job.getJobDescription() %>
                    </p>

                    <form action="${pageContext.request.contextPath}/apply-job"
                          method="post" style="margin-top:18px;">

                        <input type="hidden" name="jobId"
                               value="<%= job.getJobId() %>">

                        <button type="submit" class="btn btn-full">
                            Apply for Job
                        </button>

                    </form>

                </div>

            <% } %>

        <% } else { %>

            <div class="card">
                <h3>No jobs available right now</h3>
                <p style="color:#718096; margin-top:8px;">
                    Please check again later for new opportunities.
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
