
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.jobshare.model.User" %>
<%@ page import="com.jobshare.model.Employer" %>
<%@ page import="com.jobshare.model.Application" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (!(currentUser instanceof Employer)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    List<Application> applications =
            (List<Application>) request.getAttribute("applications");

    Integer jobId = (Integer) request.getAttribute("jobId");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Job Applications | JobShare</title>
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

    <div class="page-heading">
        <h1>Job Applications</h1>
        <p>Review applicants and manage their application status.</p>
    </div>

    <% if ("true".equals(request.getParameter("success"))) { %>
        <div class="message message-success">
            Application status updated successfully!
        </div>
    <% } %>

    <div class="card">

        <% if (applications != null && !applications.isEmpty()) { %>

            <div class="table-wrapper">
                <table>
                    <thead>
                        <tr>
                            <th>Application ID</th>
                            <th>Seeker ID</th>
                            <th>Applied On</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>

                    <tbody>

                        <% for (Application app : applications) { %>

                            <tr>
                                <td><%= app.getApplicationId() %></td>

                                <td><%= app.getSeekerId() %></td>

                                <td><%= app.getAppliedAt() %></td>

                                <td>
                                    <span class="status-badge">
                                        <%= app.getApplicationStatus() %>
                                    </span>
                                </td>

                                <td>

                                    <% if ("pending".equals(app.getApplicationStatus())) { %>

                                        <form action="${pageContext.request.contextPath}/update-application"
                                              method="post"
                                              style="display:flex; gap:8px; flex-wrap:wrap;">

                                            <input type="hidden" name="applicationId"
                                                   value="<%= app.getApplicationId() %>">

                                            <input type="hidden" name="jobId"
                                                   value="<%= jobId %>">

                                            <button type="submit" name="status"
                                                    value="accepted" class="btn">
                                                Accept
                                            </button>

                                            <button type="submit" name="status"
                                                    value="rejected" class="btn btn-danger">
                                                Reject
                                            </button>

                                        </form>

                                    <% } else { %>

                                        <span style="color:#718096;">
                                            No action available
                                        </span>

                                    <% } %>

                                </td>
                            </tr>

                        <% } %>

                    </tbody>
                </table>
            </div>

        <% } else { %>

            <h3>No applications received yet.</h3>

            <p style="color:#718096; margin-top:8px;">
                Applications for this job will appear here.
            </p>

        <% } %>

    </div>

    <div style="margin-top:20px;">
        <a href="${pageContext.request.contextPath}/employer-dashboard"
           class="btn btn-secondary">
            Back to Dashboard
        </a>
    </div>

</div>

<footer class="footer">
    © 2026 JobShare. Find opportunities. Share shifts.
</footer>

</body>
</html>
