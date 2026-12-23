<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Collections" %>
<%@ page import="com.jobshare.model.User" %>
<%@ page import="com.jobshare.model.JobSeeker" %>
<%@ page import="com.jobshare.model.Application" %>
<%@ page import="com.jobshare.model.ApplicationStatusHistory" %>
<%@ page import="com.jobshare.util.HtmlUtil" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (!(currentUser instanceof JobSeeker)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    JobSeeker seeker = (JobSeeker) currentUser;
    List<Application> myApplications = (List<Application>) request.getAttribute("myApplications");
    List<ApplicationStatusHistory> statusHistory =
            (List<ApplicationStatusHistory>) request.getAttribute("statusHistory");
    Map<String, Integer> seekerStats = (Map<String, Integer>) request.getAttribute("seekerStats");
    if (seekerStats == null) {
        seekerStats = Collections.emptyMap();
    }
    String userInit = (seeker.getName() != null && !seeker.getName().isEmpty())
            ? seeker.getName().substring(0, 1).toUpperCase() : "S";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Applications | JobShare</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2.1">
</head>
<body>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/seeker-dashboard" class="logo">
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
            <%= HtmlUtil.escape(seeker.getName()) %>
            <span class="nav-role-tag">Seeker</span>
        </span>
        <a href="${pageContext.request.contextPath}/seeker-dashboard" class="nav-link">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>
            Dashboard
        </a>
        <a href="${pageContext.request.contextPath}/jobs" class="nav-link">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            Browse Jobs
        </a>
        <a href="${pageContext.request.contextPath}/my-applications" class="nav-link active">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
            My Applications
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="nav-link">Logout</a>
    </div>
</nav>

<div class="container">

    <section class="dashboard-hero">
        <div class="dashboard-hero-left">
            <div class="hero-avatar-lg">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
            </div>
            <div>
                <h1>My Job Applications</h1>
                <p>Track every submission and view trigger-logged status transitions in real time.</p>
            </div>
        </div>
        <div class="dashboard-hero-actions">
            <a href="${pageContext.request.contextPath}/jobs" class="btn btn-white btn-sm">
                Browse More Jobs
            </a>
        </div>
    </section>

    <!-- Summary Counts -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon icon-indigo">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Total Applied</div>
                <div class="stat-value"><%= seekerStats.getOrDefault("total", 0) %></div>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon icon-amber">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Pending</div>
                <div class="stat-value"><%= seekerStats.getOrDefault("pending", 0) %></div>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon icon-emerald">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Accepted</div>
                <div class="stat-value"><%= seekerStats.getOrDefault("accepted", 0) %></div>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon icon-rose">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Rejected</div>
                <div class="stat-value"><%= seekerStats.getOrDefault("rejected", 0) %></div>
            </div>
        </div>
    </div>

    <!-- Submitted Applications Table -->
    <div class="card" style="margin-bottom:24px;">
        <div class="section-header" style="margin-bottom:14px;">
            <div>
                <h2>Submitted Applications</h2>
                <p>Joined from <code>vw_application_details</code> across jobs and companies.</p>
            </div>
        </div>

        <% if (myApplications != null && !myApplications.isEmpty()) { %>
            <div class="table-wrapper">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Job Role</th>
                            <th>Company</th>
                            <th>Location</th>
                            <th>Salary</th>
                            <th>Applied On</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Application app : myApplications) {
                            String st = app.getApplicationStatus();
                            String badgeClass = "accepted".equals(st) ? "status-accepted"
                                    : ("rejected".equals(st) ? "status-rejected" : "status-pending");
                        %>
                            <tr>
                                <td style="color:var(--muted); font-weight:600;">#<%= app.getApplicationId() %></td>
                                <td><strong><%= HtmlUtil.escape(app.getJobTitle()) %></strong></td>
                                <td style="color:var(--primary); font-weight:600;"><%= HtmlUtil.escape(app.getCompanyName()) %></td>
                                <td><%= HtmlUtil.escape(app.getLocation()) %></td>
                                <td style="color:var(--emerald); font-weight:700;">&#8377;<%= app.getSalary() %></td>
                                <td style="color:var(--muted); white-space:nowrap;"><%= HtmlUtil.formatDateTime(app.getAppliedAt()) %></td>
                                <td><span class="status <%= badgeClass %>"><%= HtmlUtil.escape(st) %></span></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } else { %>
            <div class="empty-state">
                <h3>No applications submitted yet</h3>
                <p>Browse available jobs and apply to start tracking your progress here.</p>
                <a href="${pageContext.request.contextPath}/jobs" class="btn btn-sm">Browse Jobs</a>
            </div>
        <% } %>
    </div>

    <!-- Trigger Status History Timeline -->
    <div class="card">
        <div class="section-header" style="margin-bottom:16px;">
            <div>
                <h2>Status Change Timeline</h2>
                <p>Logged automatically by the MySQL trigger whenever an employer reviews your application.</p>
            </div>
        </div>

        <% if (statusHistory != null && !statusHistory.isEmpty()) { %>
            <div class="timeline">
                <% for (ApplicationStatusHistory h : statusHistory) { %>
                    <div class="timeline-item">
                        <span class="timeline-dot"></span>
                        <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                            <strong>#<%= h.getApplicationId() %> &middot; <%= HtmlUtil.escape(h.getJobTitle()) %></strong>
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
                <h3>No status updates yet</h3>
                <p>Once an employer accepts or rejects your application, the transition will appear here.</p>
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
