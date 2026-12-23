<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.jobshare.model.User" %>
<%@ page import="com.jobshare.model.Employer" %>
<%@ page import="com.jobshare.util.HtmlUtil" %>

<%
    User currentUser = (User) session.getAttribute("loggedInUser");

    if (currentUser == null || !"employer".equals(currentUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String companyName = (currentUser instanceof Employer && ((Employer) currentUser).getCompanyName() != null)
            ? ((Employer) currentUser).getCompanyName() : "Your Company";
    String companyInit = companyName.substring(0, Math.min(2, companyName.length())).toUpperCase();
    String userInit = (currentUser.getName() != null && !currentUser.getName().isEmpty())
            ? currentUser.getName().substring(0, 1).toUpperCase() : "E";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Post a Job | JobShare</title>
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
        <a href="${pageContext.request.contextPath}/employer-dashboard" class="nav-link">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>
            Dashboard
        </a>
        <a href="${pageContext.request.contextPath}/post-job.jsp" class="nav-link active">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/></svg>
            Post a Job
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="nav-link">Logout</a>
    </div>
</nav>

<div class="container">

    <div class="section-header">
        <div class="page-heading" style="margin-bottom:0;">
            <h1>Post a New Two-Shift Job</h1>
            <p>Configure role details, shift salary, and both daily shifts for candidates.</p>
        </div>
        <a href="${pageContext.request.contextPath}/employer-dashboard" class="btn btn-outline btn-sm">
            &larr; Back to Dashboard
        </a>
    </div>

    <% String err = request.getParameter("error"); %>
    <% if ("empty".equals(err)) { %>
        <div class="message message-error">Please fill in all required job and shift fields.</div>
    <% } else if ("salary".equals(err)) { %>
        <div class="message message-error">Please enter a valid positive salary (up to 10 digits, 2 decimal places).</div>
    <% } else if ("time".equals(err)) { %>
        <div class="message message-error">Shift end time must be after the shift start time for both shifts.</div>
    <% } else if ("true".equals(err)) { %>
        <div class="message message-error">Unable to post the job. Please check your details and try again.</div>
    <% } %>

    <div class="post-job-layout">
        <div class="card">
            <form action="${pageContext.request.contextPath}/post-job" method="post" id="postJobForm">

                <div class="form-section-title">1. Role Information</div>

                <div class="form-group">
                    <label for="jobTitle">Job Title</label>
                    <input type="text" id="jobTitle" name="jobTitle"
                           placeholder="e.g. Customer Support Executive" required>
                </div>

                <div class="form-group">
                    <label for="jobDescription">Job Description</label>
                    <textarea id="jobDescription" name="jobDescription"
                              placeholder="Describe responsibilities, required skills, and shift expectations"
                              required></textarea>
                </div>

                <div class="form-section-title">2. Location &amp; Compensation</div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="location">Job Location</label>
                        <input type="text" id="location" name="location"
                               placeholder="e.g. Bengaluru" required>
                    </div>

                    <div class="form-group">
                        <label for="salary">Salary per Shift (&#8377;)</label>
                        <input type="number" id="salary" name="salary"
                               placeholder="e.g. 15000" min="1" step="0.01" required>
                    </div>
                </div>

                <div class="form-section-title">
                    <span class="shift-dot shift-dot-1"></span>
                    3. First Shift Schedule
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="firstShiftStart">Start Time</label>
                        <input type="time" id="firstShiftStart" name="firstShiftStart" required>
                    </div>
                    <div class="form-group">
                        <label for="firstShiftEnd">End Time</label>
                        <input type="time" id="firstShiftEnd" name="firstShiftEnd" required>
                    </div>
                </div>

                <div class="form-section-title">
                    <span class="shift-dot shift-dot-2"></span>
                    4. Second Shift Schedule
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="secondShiftStart">Start Time</label>
                        <input type="time" id="secondShiftStart" name="secondShiftStart" required>
                    </div>
                    <div class="form-group">
                        <label for="secondShiftEnd">End Time</label>
                        <input type="time" id="secondShiftEnd" name="secondShiftEnd" required>
                    </div>
                </div>

                <div style="display:flex; gap:12px; flex-wrap:wrap; margin-top:20px; padding-top:16px; border-top:1px solid var(--border);">
                    <button type="submit" class="btn btn-lg" style="flex:1;">
                        Publish Job Listing
                    </button>
                    <a href="${pageContext.request.contextPath}/employer-dashboard" class="btn btn-secondary btn-lg">
                        Cancel
                    </a>
                </div>
            </form>
        </div>

        <!-- Live Job Card Preview -->
        <aside class="preview-sticky">
            <div style="font-size:12px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--muted); margin-bottom:10px;">
                Live Card Preview
            </div>
            <div class="job-card">
                <div>
                    <div class="job-card-top">
                        <div class="job-card-identity">
                            <div class="company-badge"><%= HtmlUtil.escape(companyInit) %></div>
                            <div>
                                <h3 id="prevTitle">Job Title</h3>
                                <div class="job-company"><%= HtmlUtil.escape(companyName) %></div>
                            </div>
                        </div>
                        <span class="status status-open">Open</span>
                    </div>

                    <div class="job-meta-row">
                        <span class="meta-pill" id="prevLoc">Location</span>
                        <span class="meta-pill meta-salary" id="prevSal">&#8377;0 / shift</span>
                    </div>

                    <div class="shift-box">
                        <div class="shift-row">
                            <span class="shift-label"><span class="shift-dot shift-dot-1"></span>First Shift</span>
                            <span class="shift-time" id="prevS1">--:-- &ndash; --:--</span>
                        </div>
                        <div class="shift-row">
                            <span class="shift-label"><span class="shift-dot shift-dot-2"></span>Second Shift</span>
                            <span class="shift-time" id="prevS2">--:-- &ndash; --:--</span>
                        </div>
                    </div>

                    <p class="job-desc" id="prevDesc">Your job description will appear here as you type.</p>
                </div>
                <div class="job-actions">
                    <span class="btn btn-sm btn-full" style="opacity:0.7; pointer-events:none;">Apply Now</span>
                </div>
            </div>
            <p class="form-hint" style="margin-top:10px;">
                MySQL <code>CHECK</code> constraints automatically enforce positive salary and valid shift ranges.
            </p>
        </aside>
    </div>

</div>

<footer class="footer">
    <div class="footer-inner">
        <div class="footer-brand">Job<span>Share</span></div>
        <div>&copy; 2026 JobShare &mdash; Find opportunities. Share shifts.</div>
    </div>
</footer>

<script>
    const byId = id => document.getElementById(id);
    function updatePreview() {
        byId('prevTitle').textContent = byId('jobTitle').value.trim() || 'Job Title';
        byId('prevLoc').textContent = byId('location').value.trim() || 'Location';
        const sal = byId('salary').value.trim();
        byId('prevSal').textContent = (sal ? '₹' + sal : '₹0') + ' / shift';
        byId('prevDesc').textContent = byId('jobDescription').value.trim() || 'Your job description will appear here as you type.';
        const s1a = byId('firstShiftStart').value || '--:--';
        const s1b = byId('firstShiftEnd').value || '--:--';
        const s2a = byId('secondShiftStart').value || '--:--';
        const s2b = byId('secondShiftEnd').value || '--:--';
        byId('prevS1').textContent = s1a + ' – ' + s1b;
        byId('prevS2').textContent = s2a + ' – ' + s2b;
    }
    ['jobTitle', 'location', 'salary', 'jobDescription', 'firstShiftStart', 'firstShiftEnd', 'secondShiftStart', 'secondShiftEnd']
        .forEach(id => byId(id).addEventListener('input', updatePreview));
</script>

</body>
</html>
