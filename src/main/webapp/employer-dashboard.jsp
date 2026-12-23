<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.jobshare.model.User" %>
<%@ page import="com.jobshare.model.Employer" %>
<%@ page import="com.jobshare.model.EmployerStats" %>
<%@ page import="com.jobshare.model.Job" %>
<%@ page import="com.jobshare.util.HtmlUtil" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (!(currentUser instanceof Employer)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Employer employer = (Employer) currentUser;
    List<Job> jobs = (List<Job>) request.getAttribute("jobs");
    EmployerStats stats = (EmployerStats) request.getAttribute("employerStats");
    if (stats == null) {
        stats = new EmployerStats(0, 0, java.math.BigDecimal.ZERO, 0, 0, 0, 0);
    }
    String companyInit = (employer.getCompanyName() != null && !employer.getCompanyName().isEmpty())
            ? employer.getCompanyName().substring(0, Math.min(2, employer.getCompanyName().length())).toUpperCase()
            : "EM";
    String userInit = (employer.getName() != null && !employer.getName().isEmpty())
            ? employer.getName().substring(0, 1).toUpperCase() : "E";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Employer Dashboard | JobShare</title>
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
            <%= HtmlUtil.escape(employer.getName()) %>
            <span class="nav-role-tag">Employer</span>
        </span>
        <a href="${pageContext.request.contextPath}/employer-dashboard" class="nav-link active">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>
            Dashboard
        </a>
        <a href="${pageContext.request.contextPath}/post-job.jsp" class="nav-link">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/></svg>
            Post a Job
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="nav-link">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
            Logout
        </a>
    </div>
</nav>

<div class="container">

    <!-- Gradient Welcome Banner -->
    <section class="dashboard-hero">
        <div class="dashboard-hero-left">
            <div class="hero-avatar-lg"><%= HtmlUtil.escape(companyInit) %></div>
            <div>
                <h1><%= HtmlUtil.escape(employer.getCompanyName()) %></h1>
                <p>
                    <%= (employer.getCompanyDescription() == null || employer.getCompanyDescription().isEmpty())
                            ? "Manage your company's two-shift job postings and review applicants."
                            : HtmlUtil.escape(employer.getCompanyDescription()) %>
                </p>
                <div class="hero-pill-row">
                    <span class="hero-pill"><%= HtmlUtil.escape(employer.getName()) %></span>
                    <span class="hero-pill"><%= HtmlUtil.escape(employer.getEmail()) %></span>
                    <span class="hero-pill"><%= HtmlUtil.escape(employer.getContactNumber()) %></span>
                </div>
            </div>
        </div>
        <div class="dashboard-hero-actions">
            <a href="${pageContext.request.contextPath}/post-job.jsp" class="btn btn-white">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
                Post New Job
            </a>
        </div>
    </section>

    <% if ("true".equals(request.getParameter("posted")) || "true".equals(request.getParameter("success"))) { %>
        <div class="message message-success">
            Job posted successfully! Your listing is now live for job seekers.
        </div>
    <% } %>

    <% if ("true".equals(request.getParameter("statusUpdated"))) { %>
        <div class="message message-success">
            Job status updated successfully.
        </div>
    <% } %>

    <% if (request.getParameter("error") != null) { %>
        <div class="message message-error">
            Unable to update job status. Please try again.
        </div>
    <% } %>

    <!-- KPI Stats Grid (vw_employer_job_summary) -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon icon-indigo">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="7" width="20" height="14" rx="2"/><path d="M16 7V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v2"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Total Jobs</div>
                <div class="stat-value"><%= stats.getTotalJobs() %></div>
                <div class="stat-sub"><%= stats.getOpenJobs() %> currently open</div>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon icon-sky">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Applications</div>
                <div class="stat-value"><%= stats.getTotalApplications() %></div>
                <div class="stat-sub"><%= stats.getPendingCount() %> pending review</div>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon icon-emerald">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Accepted / Rejected</div>
                <div class="stat-value"><%= stats.getAcceptedCount() %> / <%= stats.getRejectedCount() %></div>
                <div class="stat-sub">Candidate decisions</div>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon icon-amber">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Avg. Shift Salary</div>
                <div class="stat-value">&#8377;<%= stats.getAvgSalary() %></div>
                <div class="stat-sub">Per posted job</div>
            </div>
        </div>
    </div>

    <div class="section-header">
        <div>
            <h2>My Job Postings</h2>
            <p>Review candidates and toggle listing availability anytime.</p>
        </div>
    </div>

    <div class="job-grid">
        <% if (jobs != null && !jobs.isEmpty()) { %>
            <% for (Job job : jobs) {
                boolean isOpen = "open".equalsIgnoreCase(job.getStatus());
            %>
                <div class="job-card">
                    <div>
                        <div class="job-card-top">
                            <div class="job-card-identity">
                                <div class="company-badge"><%= HtmlUtil.escape(companyInit) %></div>
                                <div>
                                    <h3><%= HtmlUtil.escape(job.getJobTitle()) %></h3>
                                    <div class="job-company"><%= HtmlUtil.escape(employer.getCompanyName()) %></div>
                                </div>
                            </div>
                            <span class="status <%= isOpen ? "status-open" : "status-closed" %>">
                                <%= HtmlUtil.escape(job.getStatus()) %>
                            </span>
                        </div>

                        <div class="job-meta-row">
                            <span class="meta-pill">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>
                                <%= HtmlUtil.escape(job.getLocation()) %>
                            </span>
                            <span class="meta-pill meta-salary">&#8377;<%= job.getSalary() %> / shift</span>
                            <span class="meta-pill">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg>
                                <%= job.getApplicantCount() %> applicant<%= job.getApplicantCount() == 1 ? "" : "s" %>
                            </span>
                        </div>

                        <div class="shift-box">
                            <div class="shift-row">
                                <span class="shift-label"><span class="shift-dot shift-dot-1"></span>First Shift</span>
                                <span class="shift-time"><%= HtmlUtil.formatTime(job.getFirstShiftStart()) %> &ndash; <%= HtmlUtil.formatTime(job.getFirstShiftEnd()) %></span>
                            </div>
                            <div class="shift-row">
                                <span class="shift-label"><span class="shift-dot shift-dot-2"></span>Second Shift</span>
                                <span class="shift-time"><%= HtmlUtil.formatTime(job.getSecondShiftStart()) %> &ndash; <%= HtmlUtil.formatTime(job.getSecondShiftEnd()) %></span>
                            </div>
                        </div>

                        <p class="job-desc"><%= HtmlUtil.escape(job.getJobDescription()) %></p>
                    </div>

                    <div class="job-actions">
                        <a href="${pageContext.request.contextPath}/view-applications?jobId=<%= job.getJobId() %>"
                           class="btn btn-sm" style="flex:1;">
                            View Applications (<%= job.getApplicantCount() %>)
                        </a>

                        <form action="${pageContext.request.contextPath}/toggle-job-status" method="post">
                            <input type="hidden" name="jobId" value="<%= job.getJobId() %>">
                            <input type="hidden" name="status" value="<%= isOpen ? "closed" : "open" %>">
                            <button type="submit" class="btn btn-sm btn-outline">
                                <%= isOpen ? "Close" : "Reopen" %>
                            </button>
                        </form>
                    </div>
                </div>
            <% } %>
        <% } else { %>
            <div class="card empty-state" style="grid-column: 1 / -1;">
                <div class="empty-icon">
                    <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="7" width="20" height="14" rx="2"/><path d="M16 7V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v2"/></svg>
                </div>
                <h3>No jobs posted yet</h3>
                <p>Publish your first two-shift opportunity and start receiving qualified applications.</p>
                <a href="${pageContext.request.contextPath}/post-job.jsp" class="btn">Post Your First Job</a>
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
