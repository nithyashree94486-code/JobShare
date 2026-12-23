<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In | JobShare</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2.1">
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
        <a href="${pageContext.request.contextPath}/index.jsp" class="nav-link">Home</a>
        <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-sm">Create Account</a>
    </div>
</nav>

<div class="auth-wrapper">
    <div class="auth-card">
        <div class="auth-brand-panel">
            <div class="auth-brand-content">
                <div class="logo" style="color:#fff;">
                    <span class="logo-mark" style="background:rgba(255,255,255,0.16); box-shadow:none;">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4">
                            <circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>
                        </svg>
                    </span>
                    <span class="logo-text">Job<span style="color:#a5b4fc;">Share</span></span>
                </div>

                <h2>Welcome back to smarter shift sharing.</h2>
                <p>Sign in to manage job postings, review applicants, or track your applications in real time.</p>

                <div class="auth-feature-list">
                    <div class="auth-feature-item">
                        <span class="check-circle">&#10003;</span>
                        <span>Role-based Employer &amp; Job Seeker dashboards</span>
                    </div>
                    <div class="auth-feature-item">
                        <span class="check-circle">&#10003;</span>
                        <span>Secure PBKDF2 password hashing</span>
                    </div>
                    <div class="auth-feature-item">
                        <span class="check-circle">&#10003;</span>
                        <span>Live MySQL views &amp; trigger status tracking</span>
                    </div>
                </div>
            </div>

            <div class="auth-mini-card">
                <strong style="color:#fff; display:block; margin-bottom:2px;">Two-Shift Advantage</strong>
                One full-day role split cleanly into First Shift and Second Shift opportunities.
            </div>
        </div>

        <div class="auth-form-panel">
            <h1>Sign In</h1>
            <p class="auth-subtitle">Enter your credentials to access your JobShare account.</p>

            <% String err = request.getParameter("error"); %>
            <% if ("invalid".equals(err)) { %>
                <div class="message message-error">
                    Invalid email or password. Please check your credentials and try again.
                </div>
            <% } else if ("empty".equals(err)) { %>
                <div class="message message-error">
                    Please enter both your email address and password.
                </div>
            <% } else if ("database".equals(err)) { %>
                <div class="message message-error">
                    Unable to connect to the database. Please verify your MySQL server and db.properties configuration.
                </div>
            <% } %>

            <% if ("true".equals(request.getParameter("registered"))) { %>
                <div class="message message-success">
                    Registration successful! You can now sign in with your credentials.
                </div>
            <% } %>

            <% if ("true".equals(request.getParameter("logout"))) { %>
                <div class="message message-success">
                    You have successfully logged out.
                </div>
            <% } %>

            <form action="${pageContext.request.contextPath}/login" method="post">
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <div class="input-with-icon">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>
                        <input type="email" id="email" name="email"
                               placeholder="you@example.com" required autocomplete="email">
                    </div>
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <div class="input-with-icon">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                        <input type="password" id="password" name="password"
                               placeholder="Enter your password" required autocomplete="current-password">
                    </div>
                </div>

                <button type="submit" class="btn btn-full btn-lg" style="margin-top:8px;">
                    Sign In to Account
                </button>
            </form>

            <p class="auth-footer-link">
                Don't have an account?
                <a href="${pageContext.request.contextPath}/register.jsp">Create one now</a>
            </p>
        </div>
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
