<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Collections" %>
<%@ page import="com.jobshare.model.User" %>
<%@ page import="com.jobshare.model.JobSeeker" %>
<%@ page import="com.jobshare.model.Job" %>
<%@ page import="com.jobshare.model.Application" %>
<%@ page import="com.jobshare.util.HtmlUtil" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (!(currentUser instanceof JobSeeker)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    JobSeeker seeker = (JobSeeker) currentUser;
    List<Job> jobs = (List<Job>) request.getAttribute("jobs");
    List<Job> unappliedJobs = (List<Job>) request.getAttribute("unappliedJobs");
    List<Application> myApplications = (List<Application>) request.getAttribute("myApplications");
    Map<Integer, String> appliedStatusMap = (Map<Integer, String>) request.getAttribute("appliedStatusMap");
    if (appliedStatusMap == null) {
        appliedStatusMap = Collections.emptyMap();
    }
    Map<String, Integer> seekerStats = (Map<String, Integer>) request.getAttribute("seekerStats");
    if (seekerStats == null) {
        seekerStats = Collections.emptyMap();
    }
    String recommendedShift = (String) request.getAttribute("recommendedShift");
    String userInit = (seeker.getName() != null && !seeker.getName().isEmpty())
            ? seeker.getName().substring(0, 1).toUpperCase() : "S";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Job Seeker Dashboard | JobShare</title>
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
        <a href="${pageContext.request.contextPath}/seeker-dashboard" class="nav-link active">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>
            Dashboard
        </a>
        <a href="${pageContext.request.contextPath}/jobs" class="nav-link">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            Browse Jobs
        </a>
        <a href="${pageContext.request.contextPath}/my-applications" class="nav-link">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
            My Applications
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="nav-link">Logout</a>
    </div>
</nav>

<div class="container">

    <!-- Gradient Welcome Hero -->
    <section class="dashboard-hero">
        <div class="dashboard-hero-left">
            <div class="hero-avatar-lg"><%= HtmlUtil.escape(userInit) %></div>
            <div>
                <h1>Welcome back, <%= HtmlUtil.escape(seeker.getName()) %>!</h1>
                <p>Explore flexible two-shift opportunities matched to your preferred schedule.</p>
                <div class="hero-pill-row">
                    <span class="hero-pill"><%= HtmlUtil.escape(seeker.getQualification()) %></span>
                    <span class="hero-pill">Recommended: <%= HtmlUtil.escape(recommendedShift) %></span>
                </div>
            </div>
        </div>
        <div class="dashboard-hero-actions">
            <a href="${pageContext.request.contextPath}/jobs" class="btn btn-white">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                Browse All Jobs
            </a>
        </div>
    </section>

    <% if ("true".equals(request.getParameter("applied"))) { %>
        <div class="message message-success">Your application has been submitted successfully!</div>
    <% } %>
    <% if ("true".equals(request.getParameter("duplicate"))) { %>
        <div class="message message-error">You have already applied for this job.</div>
    <% } %>
    <% if ("true".equals(request.getParameter("applyError"))) { %>
        <div class="message message-error">Unable to submit your application. Please try again.</div>
    <% } %>

    <!-- Profile Strip -->
    <div class="profile-strip">
        <div class="profile-chip">
            <span class="profile-chip-label">Qualification</span>
            <div class="profile-chip-value"><%= HtmlUtil.escape(seeker.getQualification()) %></div>
        </div>
        <div class="profile-chip">
            <span class="profile-chip-label">Preferred Shift</span>
            <div class="profile-chip-value" style="text-transform:capitalize;"><%= HtmlUtil.escape(seeker.getPreferredShift()) %> Shift</div>
        </div>
        <div class="profile-chip">
            <span class="profile-chip-label">Skills</span>
            <div class="skill-tags">
                <% String sk = seeker.getSkills() != null ? seeker.getSkills() : "";
                   for (String s : sk.split(",")) {
                       if (!s.trim().isEmpty()) { %>
                    <span class="skill-tag"><%= HtmlUtil.escape(s.trim()) %></span>
                <% } } %>
            </div>
        </div>
    </div>

    <!-- KPI Stats Grid -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon icon-indigo">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Applications Sent</div>
                <div class="stat-value"><%= seekerStats.getOrDefault("total", 0) %></div>
                <div class="stat-sub">Total submitted</div>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon icon-amber">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Pending Review</div>
                <div class="stat-value"><%= seekerStats.getOrDefault("pending", 0) %></div>
                <div class="stat-sub">Awaiting employer</div>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon icon-emerald">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Accepted</div>
                <div class="stat-value"><%= seekerStats.getOrDefault("accepted", 0) %></div>
                <div class="stat-sub">Approved roles</div>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon icon-sky">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="7" width="20" height="14" rx="2"/><path d="M16 7V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v2"/></svg>
            </div>
            <div class="stat-content">
                <div class="stat-label">Open Roles Left</div>
                <div class="stat-value"><%= unappliedJobs != null ? unappliedJobs.size() : 0 %></div>
                <div class="stat-sub">Not yet applied</div>
            </div>
        </div>
    </div>

    <!-- Recent Applications Tracker -->
    <div class="card" style="margin-bottom:28px;">
        <div class="section-header" style="margin-bottom:14px;">
            <div>
                <h2>My Recent Applications</h2>
                <p>Live status tracker for your submitted applications.</p>
            </div>
            <a href="${pageContext.request.contextPath}/my-applications" class="btn btn-sm btn-secondary">
                View Full History &rarr;
            </a>
        </div>

        <% if (myApplications != null && !myApplications.isEmpty()) { %>
            <div class="table-wrapper">
                <table>
                    <thead>
                        <tr>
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
            <div class="empty-state" style="padding:26px;">
                <h3>No applications yet</h3>
                <p>Explore the available two-shift jobs below and submit your first application.</p>
            </div>
        <% } %>
    </div>

    <!-- Available Job Opportunities -->
    <div class="section-header">
        <div>
            <h2>Available Job Opportunities</h2>
            <p>Green badges highlight shifts that match your preference.</p>
        </div>
        <a href="${pageContext.request.contextPath}/jobs" class="btn btn-sm btn-outline">
            Search &amp; Filter Jobs
        </a>
    </div>

    <div class="job-grid">
        <% if (jobs != null && !jobs.isEmpty()) { %>
            <% for (Job job : jobs) {
                String appliedStatus = appliedStatusMap.get(job.getJobId());
                boolean matchFirst = "First Shift".equals(recommendedShift) || "Both Shifts".equals(recommendedShift);
                boolean matchSecond = "Second Shift".equals(recommendedShift) || "Both Shifts".equals(recommendedShift);
                String compName = job.getCompanyName() != null ? job.getCompanyName() : "JobShare";
                String compInit = compName.substring(0, Math.min(2, compName.length())).toUpperCase();
            %>
                <div class="job-card">
                    <div>
                        <div class="job-card-top">
                            <div class="job-card-identity">
                                <div class="company-badge"><%= HtmlUtil.escape(compInit) %></div>
                                <div>
                                    <h3><%= HtmlUtil.escape(job.getJobTitle()) %></h3>
                                    <div class="job-company"><%= HtmlUtil.escape(compName) %></div>
                                </div>
                            </div>
                            <span class="status status-open"><%= HtmlUtil.escape(job.getStatus()) %></span>
                        </div>

                        <div class="job-meta-row">
                            <span class="meta-pill">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>
                                <%= HtmlUtil.escape(job.getLocation()) %>
                            </span>
                            <span class="meta-pill meta-salary">&#8377;<%= job.getSalary() %> / shift</span>
                            <span class="meta-pill"><%= job.getApplicantCount() %> applied</span>
                        </div>

                        <div class="shift-box">
                            <div class="shift-row">
                                <span class="shift-label">
                                    <span class="shift-dot shift-dot-1"></span>
                                    First Shift
                                    <% if (matchFirst) { %><span class="tag-match">Match</span><% } %>
                                </span>
                                <span class="shift-time"><%= HtmlUtil.formatTime(job.getFirstShiftStart()) %> &ndash; <%= HtmlUtil.formatTime(job.getFirstShiftEnd()) %></span>
                            </div>
                            <div class="shift-row">
                                <span class="shift-label">
                                    <span class="shift-dot shift-dot-2"></span>
                                    Second Shift
                                    <% if (matchSecond) { %><span class="tag-match">Match</span><% } %>
                                </span>
                                <span class="shift-time"><%= HtmlUtil.formatTime(job.getSecondShiftStart()) %> &ndash; <%= HtmlUtil.formatTime(job.getSecondShiftEnd()) %></span>
                            </div>
                        </div>

                        <p class="job-desc"><%= HtmlUtil.escape(job.getJobDescription()) %></p>
                    </div>

                    <div class="job-actions">
                        <% if (appliedStatus != null) {
                            String badgeClass = "accepted".equals(appliedStatus) ? "status-accepted"
                                    : ("rejected".equals(appliedStatus) ? "status-rejected" : "status-pending");
                        %>
                            <span class="status <%= badgeClass %>" style="padding:7px 14px; font-size:12px;">
                                Applied (<%= HtmlUtil.escape(appliedStatus) %>)
                            </span>
                        <% } else { %>
                            <form action="${pageContext.request.contextPath}/apply-job" method="post" style="width:100%;">
                                <input type="hidden" name="jobId" value="<%= job.getJobId() %>">
                                <input type="hidden" name="source" value="dashboard">
                                <button type="submit" class="btn btn-full">Apply for Job</button>
                            </form>
                        <% } %>
                    </div>
                </div>
            <% } %>
        <% } else { %>
            <div class="card empty-state" style="grid-column: 1 / -1;">
                <h3>No open jobs right now</h3>
                <p>Check back later for new two-shift opportunities.</p>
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
