<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.jobshare.model.User" %>
<%
    User currentUser = (User) session.getAttribute("loggedInUser");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JobShare | Modern Two-Shift Job Sharing Platform</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2.1">
    <style>
        .landing-hero {
            background: linear-gradient(135deg, #0f172a 0%, #1e1b4b 52%, #3730a3 100%);
            color: #ffffff;
            position: relative;
            z-index: 1;
            flex-shrink: 0;
            width: 100%;
            height: auto;
            overflow: hidden;
            padding: 72px 6% 80px;
        }
        .landing-hero::before {
            content: '';
            position: absolute;
            inset: 0;
            background-image: radial-gradient(rgba(255, 255, 255, 0.11) 1px, transparent 1px);
            background-size: 24px 24px;
            pointer-events: none;
        }
        .landing-hero::after {
            content: '';
            position: absolute;
            width: 520px;
            height: 520px;
            right: -140px;
            top: -160px;
            background: radial-gradient(circle, rgba(99, 102, 241, 0.35), transparent 70%);
            pointer-events: none;
        }
        .landing-hero-inner {
            max-width: 1220px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: 1.15fr 0.85fr;
            gap: 48px;
            align-items: center;
            position: relative;
            z-index: 1;
        }
        .hero-eyebrow {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: rgba(255, 255, 255, 0.12);
            border: 1px solid rgba(255, 255, 255, 0.22);
            color: #e0e7ff;
            font-size: 12.5px;
            font-weight: 600;
            padding: 6px 14px;
            border-radius: 999px;
            margin-bottom: 20px;
        }
        .eyebrow-dot {
            width: 8px;
            height: 8px;
            border-radius: 999px;
            background: #34d399;
        }
        .landing-hero h1 {
            font-size: 48px;
            line-height: 1.12;
            font-weight: 800;
            color: #ffffff;
            margin-bottom: 18px;
        }
        .landing-hero h1 span {
            background: linear-gradient(90deg, #a5b4fc, #6ee7b7);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        .landing-hero p.lead {
            font-size: 16px;
            color: #cbd5e1;
            max-width: 540px;
            margin-bottom: 28px;
            line-height: 1.65;
        }
        .hero-cta-row {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }
        .hero-stats-inline {
            display: flex;
            gap: 28px;
            flex-wrap: wrap;
            margin-top: 34px;
            padding-top: 24px;
            border-top: 1px solid rgba(255, 255, 255, 0.14);
        }
        .hero-stat-item strong {
            display: block;
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 20px;
            color: #ffffff;
        }
        .hero-stat-item span {
            font-size: 12px;
            color: #94a3b8;
        }

        /* Hero Showcase Job Card */
        .showcase-stack {
            display: flex;
            flex-direction: column;
            gap: 14px;
        }
        .showcase-card {
            background: #ffffff;
            color: var(--text);
            border-radius: 18px;
            padding: 22px;
            box-shadow: 0 24px 48px -12px rgba(0, 0, 0, 0.42);
            border: 1px solid rgba(255, 255, 255, 0.8);
        }
        .shift-visual-bar {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 8px;
            margin: 14px 0;
        }
        .shift-segment {
            border-radius: 10px;
            padding: 10px 12px;
            font-size: 12px;
        }
        .shift-segment-1 {
            background: #fffbeb;
            border: 1px solid #fde68a;
            color: #92400e;
        }
        .shift-segment-2 {
            background: #eef2ff;
            border: 1px solid #c7d2fe;
            color: #3730a3;
        }
        .shift-segment strong {
            display: block;
            font-size: 11px;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            margin-bottom: 2px;
        }
        .showcase-toast {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(8px);
            border: 1px solid rgba(255, 255, 255, 0.2);
            border-radius: 14px;
            padding: 13px 16px;
            display: flex;
            align-items: center;
            gap: 12px;
            color: #f1f5f9;
            font-size: 13px;
        }
        .toast-icon {
            width: 34px;
            height: 34px;
            border-radius: 10px;
            background: rgba(16, 185, 129, 0.22);
            color: #6ee7b7;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }

        /* Capability Strip */
        .cap-strip {
            background: var(--surface);
            border-bottom: 1px solid var(--border);
            padding: 18px 6%;
            position: relative;
            z-index: 2;
            flex-shrink: 0;
            width: 100%;
        }
        .cap-strip-inner {
            max-width: 1220px;
            margin: 0 auto;
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 14px;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-secondary);
        }
        .cap-item {
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .cap-item svg {
            width: 17px;
            height: 17px;
            color: var(--primary);
        }

        /* Sections */
        .landing-section {
            max-width: 1220px;
            width: 100%;
            margin: 0 auto;
            padding: 64px 6% 12px;
            flex-shrink: 0;
        }
        .section-center-head {
            text-align: center;
            max-width: 620px;
            margin: 0 auto 38px;
        }
        .section-tag {
            display: inline-block;
            font-size: 11.5px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.08em;
            color: var(--primary);
            background: var(--primary-soft);
            padding: 4px 12px;
            border-radius: 999px;
            margin-bottom: 10px;
        }
        .section-center-head h2 {
            font-size: 30px;
            font-weight: 800;
            color: var(--brand-950);
            margin-bottom: 8px;
        }
        .section-center-head p {
            color: var(--muted);
            font-size: 15px;
        }

        .steps-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 22px;
        }
        .step-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-lg);
            padding: 26px;
            box-shadow: var(--shadow-xs);
            transition: transform var(--transition), box-shadow var(--transition);
        }
        .step-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-md);
        }
        .step-badge {
            width: 40px;
            height: 40px;
            border-radius: 12px;
            background: linear-gradient(135deg, var(--primary), #7c3aed);
            color: #fff;
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-weight: 800;
            font-size: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 16px;
        }
        .step-card h3 {
            font-size: 17px;
            color: var(--brand-950);
            margin-bottom: 8px;
        }
        .step-card p {
            font-size: 13.5px;
            color: var(--muted);
        }

        /* Role Cards */
        .role-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 22px;
            padding-bottom: 64px;
        }
        .role-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-xl);
            padding: 32px;
            box-shadow: var(--shadow-sm);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            transition: transform var(--transition), box-shadow var(--transition);
        }
        .role-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-md);
        }
        .role-card-dark {
            background: linear-gradient(145deg, #1e1b4b, #312e81);
            color: #fff;
            border-color: transparent;
        }
        .role-card h3 {
            font-size: 22px;
            margin-bottom: 8px;
        }
        .role-card p {
            font-size: 14px;
            color: var(--muted);
            margin-bottom: 20px;
        }
        .role-card-dark p {
            color: #c7d2fe;
        }
        .role-checklist {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 10px;
            margin-bottom: 26px;
            font-size: 13.5px;
        }
        .role-checklist li {
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .role-check {
            width: 20px;
            height: 20px;
            border-radius: 999px;
            background: var(--emerald-soft);
            color: var(--emerald);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 11px;
            font-weight: 800;
            flex-shrink: 0;
        }
        .role-card-dark .role-check {
            background: rgba(52, 211, 153, 0.22);
            color: #6ee7b7;
        }

        @media (max-width: 920px) {
            .landing-hero-inner,
            .steps-grid,
            .role-grid {
                grid-template-columns: 1fr;
            }
            .landing-hero h1 {
                font-size: 36px;
            }
        }
    </style>
</head>
<body>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/index.jsp" class="logo">
        <span class="logo-mark">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                <circle cx="12" cy="12" r="9"/>
                <path d="M12 7v5l3 2"/>
            </svg>
        </span>
        <span class="logo-text">Job<span>Share</span></span>
    </a>

    <div class="nav-links">
        <a href="#how-it-works" class="nav-link">How it Works</a>
        <a href="#roles" class="nav-link">For Teams &amp; Talent</a>
        <% if (currentUser != null) { %>
            <a href="${pageContext.request.contextPath}/<%= currentUser.getDashboardPath() %>" class="btn btn-sm">
                Open Dashboard
            </a>
            <a href="${pageContext.request.contextPath}/logout" class="nav-link">Logout</a>
        <% } else { %>
            <a href="${pageContext.request.contextPath}/login.jsp" class="nav-link">Sign In</a>
            <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-sm">Get Started</a>
        <% } %>
    </div>
</nav>

<section class="landing-hero">
    <div class="landing-hero-inner">
        <div>
            <span class="hero-eyebrow">
                <span class="eyebrow-dot"></span>
                Flexible Two-Shift Job Sharing Platform
            </span>
            <h1>
                Share Shifts.<br>
                <span>Double Opportunity.</span><br>
                Work Smarter.
            </h1>
            <p class="lead">
                JobShare pairs employers with skilled candidates through structured morning
                and afternoon shifts. Post roles once, cover both shifts seamlessly, and
                track every application with transparent status history.
            </p>
            <div class="hero-cta-row">
                <% if (currentUser != null) { %>
                    <a href="${pageContext.request.contextPath}/<%= currentUser.getDashboardPath() %>" class="btn btn-white btn-lg">
                        Go to My Dashboard
                    </a>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-white btn-lg">
                        Create Free Account
                    </a>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-glass btn-lg">
                        Sign In to JobShare
                    </a>
                <% } %>
            </div>
            <div class="hero-stats-inline">
                <div class="hero-stat-item">
                    <strong>2 Shifts</strong>
                    <span>Per Job Posting</span>
                </div>
                <div class="hero-stat-item">
                    <strong>3NF MySQL</strong>
                    <span>Normalized Schema</span>
                </div>
                <div class="hero-stat-item">
                    <strong>Live Audit</strong>
                    <span>Trigger Status History</span>
                </div>
            </div>
        </div>

        <div class="showcase-stack">
            <div class="showcase-card">
                <div class="job-card-top" style="margin-bottom:8px;">
                    <div class="job-card-identity">
                        <div class="company-badge">IN</div>
                        <div>
                            <h3 style="font-size:16px;">Software Developer Intern</h3>
                            <div class="job-company">Innovamax &bull; Bengaluru</div>
                        </div>
                    </div>
                    <span class="status status-open">Open</span>
                </div>

                <div class="shift-visual-bar">
                    <div class="shift-segment shift-segment-1">
                        <strong>First Shift</strong>
                        09:00 AM &ndash; 01:00 PM
                    </div>
                    <div class="shift-segment shift-segment-2">
                        <strong>Second Shift</strong>
                        02:00 PM &ndash; 06:00 PM
                    </div>
                </div>

                <div style="display:flex; justify-content:space-between; align-items:center; padding-top:10px; border-top:1px solid var(--border); font-size:13px;">
                    <span style="color:var(--emerald); font-weight:800; font-size:15px;">&#8377;15,000 <small style="font-weight:500; color:var(--muted);">/ shift</small></span>
                    <span class="tag-match">Shift Match</span>
                </div>
            </div>

            <div class="showcase-toast">
                <div class="toast-icon">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <polyline points="20 6 9 17 4 12"/>
                    </svg>
                </div>
                <div>
                    <strong style="color:#fff; display:block; font-size:13px;">Application Accepted &amp; Logged</strong>
                    <span style="color:#cbd5e1; font-size:12px;">MySQL trigger updated <code>application_status_history</code></span>
                </div>
            </div>
        </div>
    </div>
</section>

<div class="cap-strip">
    <div class="cap-strip-inner">
        <span class="cap-item">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
            PBKDF2 Password Security
        </span>
        <span class="cap-item">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><ellipse cx="12" cy="5" rx="9" ry="3"/><path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3"/><path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5"/></svg>
            Stored Procedures &amp; Transactions
        </span>
        <span class="cap-item">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg>
            Two-Shift Matching Engine
        </span>
        <span class="cap-item">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>
            Duplicate Application Prevention
        </span>
    </div>
</div>

<section id="how-it-works" class="landing-section">
    <div class="section-center-head">
        <span class="section-tag">How It Works</span>
        <h2>From Posting to Hiring in 3 Simple Steps</h2>
        <p>Built on a clean relational workflow that keeps employers and job seekers in sync.</p>
    </div>

    <div class="steps-grid">
        <div class="step-card">
            <div class="step-badge">1</div>
            <h3>Employers Post Two-Shift Jobs</h3>
            <p>Define role details, salary per shift, and distinct First Shift and Second Shift timings with built-in database CHECK validation.</p>
        </div>
        <div class="step-card">
            <div class="step-badge">2</div>
            <h3>Seekers Match &amp; Apply</h3>
            <p>Candidates search open jobs by keyword or location, see recommended shift matches, and submit duplicate-safe applications.</p>
        </div>
        <div class="step-card">
            <div class="step-badge">3</div>
            <h3>Review &amp; Auto-Audit</h3>
            <p>Employers accept or reject applicants from joined profile views while MySQL triggers log every status transition automatically.</p>
        </div>
    </div>
</section>

<section id="roles" class="landing-section">
    <div class="section-center-head">
        <span class="section-tag">Role-Based Portals</span>
        <h2>Designed for Both Sides of Hiring</h2>
        <p>Choose your account type and jump directly into a dedicated dashboard.</p>
    </div>

    <div class="role-grid">
        <div class="role-card">
            <div>
                <h3>For Job Seekers</h3>
                <p>Find flexible morning or afternoon roles that fit around your college, family, or other commitments.</p>
                <ul class="role-checklist">
                    <li><span class="role-check">&#10003;</span> Shift preference-based job recommendations</li>
                    <li><span class="role-check">&#10003;</span> Keyword &amp; location search across open jobs</li>
                    <li><span class="role-check">&#10003;</span> Duplicate-safe one-click applications</li>
                    <li><span class="role-check">&#10003;</span> Real-time status tracking &amp; audit timeline</li>
                </ul>
            </div>
            <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-full">
                Register as Job Seeker
            </a>
        </div>

        <div class="role-card role-card-dark">
            <div>
                <h3>For Employers</h3>
                <p>Fill full-day roles with two dedicated candidates and manage every applicant from one dashboard.</p>
                <ul class="role-checklist">
                    <li><span class="role-check">&#10003;</span> Live aggregate stats powered by MySQL views</li>
                    <li><span class="role-check">&#10003;</span> Post &amp; toggle open/closed job listings</li>
                    <li><span class="role-check">&#10003;</span> Full candidate skills &amp; qualification view</li>
                    <li><span class="role-check">&#10003;</span> Transactional accept/reject with history log</li>
                </ul>
            </div>
            <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-white btn-full">
                Register as Employer
            </a>
        </div>
    </div>
</section>

<footer class="footer">
    <div class="footer-inner">
        <div class="footer-brand">Job<span>Share</span></div>
        <div>&copy; 2026 JobShare &mdash; Relational DBMS Job Sharing Platform (MySQL 8 &amp; Java 21)</div>
    </div>
</footer>

</body>
</html>
