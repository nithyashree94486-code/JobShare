<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Collections" %>
<%@ page import="com.jobshare.model.User" %>
<%@ page import="com.jobshare.model.JobSeeker" %>
<%@ page import="com.jobshare.model.Job" %>
<%@ page import="com.jobshare.util.HtmlUtil" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (!(currentUser instanceof JobSeeker)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    JobSeeker seeker = (JobSeeker) currentUser;
    List<Job> jobs = (List<Job>) request.getAttribute("jobs");
    Map<Integer, String> appliedStatusMap = (Map<Integer, String>) request.getAttribute("appliedStatusMap");
    if (appliedStatusMap == null) {
        appliedStatusMap = Collections.emptyMap();
    }
    String recommendedShift = (String) request.getAttribute("recommendedShift");
    String searchQuery = (String) request.getAttribute("searchQuery");
    String searchLocation = (String) request.getAttribute("searchLocation");
    String userInit = (seeker.getName() != null && !seeker.getName().isEmpty())
            ? seeker.getName().substring(0, 1).toUpperCase() : "S";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Browse Jobs | JobShare</title>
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
        <a href="${pageContext.request.contextPath}/jobs" class="nav-link active">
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

    <section class="dashboard-hero">
        <div class="dashboard-hero-left">
            <div class="hero-avatar-lg">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            </div>
            <div>
                <h1>Browse Open Jobs</h1>
                <p>Search by title, skill, company, or location &mdash; powered by <code>vw_open_jobs_details</code>.</p>
                <div class="hero-pill-row">
                    <span class="hero-pill"><%= jobs != null ? jobs.size() : 0 %> open position<%= (jobs != null && jobs.size() == 1) ? "" : "s" %></span>
                    <span class="hero-pill">Preferred: <%= HtmlUtil.escape(recommendedShift) %></span>
                </div>
            </div>
        </div>
    </section>

    <% if ("true".equals(request.getParameter("applied"))) { %>
        <div class="message message-success">
            Your application has been submitted! Track it anytime in
            <a href="${pageContext.request.contextPath}/my-applications" style="text-decoration:underline; font-weight:700;">My Applications</a>.
        </div>
    <% } %>
    <% if ("true".equals(request.getParameter("duplicate"))) { %>
        <div class="message message-error">
            You have already applied for this job! Duplicate applications are prevented by the database.
        </div>
    <% } %>
    <% if ("true".equals(request.getParameter("applyError"))) { %>
        <div class="message message-error">
            Something went wrong. Your application could not be submitted. Please try again.
        </div>
    <% } %>

    <!-- Elevated Search & Filter Card -->
    <div class="filter-card">
        <form action="${pageContext.request.contextPath}/jobs" method="get" class="filter-bar">
            <div class="form-group">
                <label for="q">Keyword, Skill, or Company</label>
                <div class="input-with-icon">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                    <input type="text" id="q" name="q"
                           value="<%= HtmlUtil.escape(searchQuery) %>"
                           placeholder="e.g. Developer, SQL, Innovamax">
                </div>
            </div>

            <div class="form-group">
                <label for="location">Location</label>
                <div class="input-with-icon">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>
                    <input type="text" id="location" name="location"
                           value="<%= HtmlUtil.escape(searchLocation) %>"
                           placeholder="e.g. Bengaluru">
                </div>
            </div>

            <button type="submit" class="btn">Search Jobs</button>
            <a href="${pageContext.request.contextPath}/jobs" class="btn btn-secondary">Reset</a>
        </form>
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
                                Already Applied (<%= HtmlUtil.escape(appliedStatus) %>)
                            </span>
                        <% } else { %>
                            <form action="${pageContext.request.contextPath}/apply-job" method="post" style="width:100%;">
                                <input type="hidden" name="jobId" value="<%= job.getJobId() %>">
                                <button type="submit" class="btn btn-full">Apply Now</button>
                            </form>
                        <% } %>
                    </div>
                </div>
            <% } %>
        <% } else { %>
            <div class="card empty-state" style="grid-column: 1 / -1;">
                <div class="empty-icon">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                </div>
                <h3>No matching jobs found</h3>
                <p>Try clearing your search filters or check back later for new job postings.</p>
                <a href="${pageContext.request.contextPath}/jobs" class="btn btn-secondary btn-sm">Clear Filters</a>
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
