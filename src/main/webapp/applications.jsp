<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.jobshare.model.User" %>
<%@ page import="com.jobshare.model.Employer" %>
<%@ page import="com.jobshare.model.Job" %>
<%@ page import="com.jobshare.model.Application" %>
<%@ page import="com.jobshare.model.ApplicationStatusHistory" %>
<%@ page import="com.jobshare.util.HtmlUtil" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (!(currentUser instanceof Employer)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Job job = (Job) request.getAttribute("job");
    List<Application> applications = (List<Application>) request.getAttribute("applications");
    List<ApplicationStatusHistory> statusHistory =
            (List<ApplicationStatusHistory>) request.getAttribute("statusHistory");
    Integer jobId = (Integer) request.getAttribute("jobId");
    String userInit = (currentUser.getName() != null && !currentUser.getName().isEmpty())
            ? currentUser.getName().substring(0, 1).toUpperCase() : "E";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Job Applications | JobShare</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2.1">
</head>
<body>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/employer-dashboard" class="logo">
        <span class="logo-mark">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                <circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>
            </svg>
        </span>
        <span class="logo-text">Job<span>Share</span></span>
    </a>

    <div class="nav-links">
        <span class="nav-user-pill">
            <span class="nav-avatar"><%= HtmlUtil.escape(userInit) %></span>
            <%= HtmlUtil.escape(currentUser.getName()) %>
            <span class="nav-role-tag">Employer</span>
        </span>
        <a href="${pageContext.request.contextPath}/employer-dashboard" class="nav-link active">Dashboard</a>
        <a href="${pageContext.request.contextPath}/post-job.jsp" class="nav-link">Post a Job</a>
        <a href="${pageContext.request.contextPath}/logout" class="nav-link">Logout</a>
    </div>
</nav>

<div class="container">

    <section class="dashboard-hero">
        <div class="dashboard-hero-left">
            <div class="hero-avatar-lg">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
            </div>
            <div>
                <h1><%= job != null ? HtmlUtil.escape(job.getJobTitle()) : "Job Applications" %></h1>
                <p>Review candidates from <code>vw_application_details</code> and record hiring decisions.</p>
                <% if (job != null) { %>
                    <div class="hero-pill-row">
                        <span class="hero-pill"><%= HtmlUtil.escape(job.getLocation()) %></span>
                        <span class="hero-pill">&#8377;<%= job.getSalary() %> / shift</span>
                        <span class="hero-pill"><%= applications != null ? applications.size() : 0 %> applicants</span>
                        <span class="hero-pill">Status: <%= HtmlUtil.escape(job.getStatus()) %></span>
                    </div>
                <% } %>
            </div>
        </div>
        <div class="dashboard-hero-actions">
            <a href="${pageContext.request.contextPath}/employer-dashboard" class="btn btn-white btn-sm">
                &larr; Back to Dashboard
            </a>
        </div>
    </section>

    <% if ("true".equals(request.getParameter("success"))) { %>
        <div class="message message-success">
            Application status updated! The change has been logged automatically by the MySQL trigger.
        </div>
    <% } %>

    <% if ("true".equals(request.getParameter("error"))) { %>
        <div class="message message-error">
            Unable to update application status. Please try again.
        </div>
    <% } %>

    <div class="card" style="margin-bottom:24px;">
        <div class="section-header" style="margin-bottom:14px;">
            <div>
                <h2>Candidate Applications</h2>
                <p>Accept or reject pending applicants via transactional stored procedure.</p>
            </div>
        </div>

        <% if (applications != null && !applications.isEmpty()) { %>
            <div class="table-wrapper">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Applicant</th>
                            <th>Qualification &amp; Skills</th>
                            <th>Shift Pref</th>
                            <th>Applied On</th>
                            <th>Status</th>
                            <th>Decision</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Application app : applications) {
                            String st = app.getApplicationStatus();
                            String badgeClass = "accepted".equals(st) ? "status-accepted"
                                    : ("rejected".equals(st) ? "status-rejected" : "status-pending");
                            String seekerName = app.getSeekerName() != null ? app.getSeekerName() : "S";
                            String init = seekerName.substring(0, 1).toUpperCase();
                        %>
                            <tr>
                                <td style="color:var(--muted); font-weight:600;">#<%= app.getApplicationId() %></td>
                                <td>
                                    <div class="applicant-cell">
                                        <span class="applicant-avatar"><%= HtmlUtil.escape(init) %></span>
                                        <div>
                                            <strong><%= HtmlUtil.escape(app.getSeekerName()) %></strong><br>
                                            <span style="color:var(--muted); font-size:12px;"><%= HtmlUtil.escape(app.getSeekerEmail()) %></span>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <strong style="font-size:12.5px;"><%= HtmlUtil.escape(app.getSeekerQualification()) %></strong>
                                    <div class="skill-tags">
                                        <% String sk = app.getSeekerSkills() != null ? app.getSeekerSkills() : "";
                                           for (String s : sk.split(",")) {
                                               if (!s.trim().isEmpty()) { %>
                                            <span class="skill-tag"><%= HtmlUtil.escape(s.trim()) %></span>
                                        <% } } %>
                                    </div>
                                </td>
                                <td style="text-transform:capitalize; font-weight:600;"><%= HtmlUtil.escape(app.getSeekerPreferredShift()) %></td>
                                <td style="color:var(--muted); white-space:nowrap;"><%= HtmlUtil.formatDateTime(app.getAppliedAt()) %></td>
                                <td>
                                    <span class="status <%= badgeClass %>"><%= HtmlUtil.escape(st) %></span>
                                </td>
                                <td>
                                    <% if ("pending".equals(st)) { %>
                                        <form action="${pageContext.request.contextPath}/update-application"
                                              method="post"
                                              style="display:flex; gap:8px; flex-wrap:wrap;">
                                            <input type="hidden" name="applicationId" value="<%= app.getApplicationId() %>">
                                            <input type="hidden" name="jobId" value="<%= jobId %>">
                                            <button type="submit" name="status" value="accepted" class="btn btn-sm btn-success">Accept</button>
                                            <button type="submit" name="status" value="rejected" class="btn btn-sm btn-danger">Reject</button>
                                        </form>
                                    <% } else { %>
                                        <span style="color:var(--muted); font-size:12px; font-weight:600;">Decision recorded</span>
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } else { %>
            <div class="empty-state">
                <h3>No applications received yet</h3>
                <p>Applications submitted by job seekers for this posting will appear here.</p>
            </div>
        <% } %>
    </div>

    <!-- Trigger Audit Timeline -->
    <div class="card">
        <div class="section-header" style="margin-bottom:16px;">
            <div>
                <h2>Status Change Audit Timeline</h2>
                <p>Automatically recorded by the <code>track_application_status</code> MySQL trigger.</p>
            </div>
        </div>

        <% if (statusHistory != null && !statusHistory.isEmpty()) { %>
            <div class="timeline">
                <% for (ApplicationStatusHistory h : statusHistory) { %>
                    <div class="timeline-item">
                        <span class="timeline-dot"></span>
                        <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                            <strong>#<%= h.getApplicationId() %> &middot; <%= HtmlUtil.escape(h.getSeekerName()) %></strong>
                            <span class="status status-pending"><%= HtmlUtil.escape(h.getOldStatus()) %></span>
                            <span style="color:var(--muted); font-weight:700;">&rarr;</span>
                            <span class="status <%= "accepted".equals(h.getNewStatus()) ? "status-accepted" : "status-rejected" %>">
                                <%= HtmlUtil.escape(h.getNewStatus()) %>
                            </span>
                        </div>
                        <span style="font-size:12px; color:var(--muted);"><%= HtmlUtil.formatDateTime(h.getChangedAt()) %></span>
                    </div>
                <% } %>
            </div>
        <% } else { %>
            <div class="empty-state" style="padding:26px;">
                <h3>No status transitions recorded yet</h3>
                <p>Accepting or rejecting a pending application will automatically add a timestamped audit entry here.</p>
            </div>
        <% } %>
    </div>

</div>

<footer class="footer">
    <div class="footer-inner">
        <div class="footer-brand">Job<span>Share</span></div>
        <div>&copy; 2026 JobShare &mdash; Find opportunities. Share shifts.</div>
    </div>
</footer>

</body>
</html>
