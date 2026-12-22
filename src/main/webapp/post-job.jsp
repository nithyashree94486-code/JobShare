
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.jobshare.model.User" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (currentUser == null || !"employer".equals(currentUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Post a Job | JobShare</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/employer-dashboard" class="logo">
        Job<span>Share</span>
    </a>

    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/employer-dashboard">Dashboard</a>
        <a href="${pageContext.request.contextPath}/logout">Logout</a>
    </div>
</nav>

<div class="container">

    <div class="card form-card" style="max-width:650px;">

        <div class="page-heading">
            <h1>Post a New Job</h1>
            <p>Provide job details and define the two available shifts.</p>
        </div>

        <% if ("true".equals(request.getParameter("error"))) { %>
            <div class="message message-error">
                Unable to post the job. Please check your details and try again.
            </div>
        <% } %>

        <form action="${pageContext.request.contextPath}/post-job" method="post">

            <div class="form-group">
                <label for="jobTitle">Job Title</label>
                <input type="text" id="jobTitle" name="jobTitle"
                       placeholder="Example: Customer Support Executive" required>
            </div>

            <div class="form-group">
                <label for="jobDescription">Job Description</label>
                <textarea id="jobDescription" name="jobDescription"
                          placeholder="Describe the job responsibilities and requirements"
                          required></textarea>
            </div>

            <div class="form-group">
                <label for="location">Job Location</label>
                <input type="text" id="location" name="location"
                       placeholder="Example: Bengaluru" required>
            </div>

            <div class="form-group">
                <label for="salary">Salary (₹)</label>
                <input type="number" id="salary" name="salary"
                       placeholder="Enter salary" min="0" step="0.01" required>
                <p style="font-size:11px; color:#718096; margin-top:5px;">
                    Enter the salary offered for each shift.
                </p>
            </div>

            <div style="margin:25px 0 15px;">
                <h3 style="color:#183b66;">First Shift</h3>
                <p style="font-size:12px; color:#718096;">
                    Set the working hours for the first candidate.
                </p>
            </div>

            <div class="form-group">
                <label for="firstShiftStart">Start Time</label>
                <input type="time" id="firstShiftStart"
                       name="firstShiftStart" required>
            </div>

            <div class="form-group">
                <label for="firstShiftEnd">End Time</label>
                <input type="time" id="firstShiftEnd"
                       name="firstShiftEnd" required>
            </div>

            <div style="margin:25px 0 15px;">
                <h3 style="color:#183b66;">Second Shift</h3>
                <p style="font-size:12px; color:#718096;">
                    Set the working hours for the second candidate.
                </p>
            </div>

            <div class="form-group">
                <label for="secondShiftStart">Start Time</label>
                <input type="time" id="secondShiftStart"
                       name="secondShiftStart" required>
            </div>

            <div class="form-group">
                <label for="secondShiftEnd">End Time</label>
                <input type="time" id="secondShiftEnd"
                       name="secondShiftEnd" required>
            </div>

            <button type="submit" class="btn btn-full">
                Publish Job
            </button>

        </form>

    </div>

</div>

<footer class="footer">
    © 2026 JobShare. Find opportunities. Share shifts.
</footer>

</body>
</html>
ss