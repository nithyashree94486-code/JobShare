
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | JobShare</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/index.jsp" class="logo">
        Job<span>Share</span>
    </a>
    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/index.jsp">Home</a>
        <a href="${pageContext.request.contextPath}/register.jsp">Create Account</a>
    </div>
</nav>

<div class="container">
    <div class="card form-card">

        <div class="page-heading">
            <h1>Welcome Back!</h1>
            <p>Login to continue to your JobShare account.</p>
        </div>

        <% if ("invalid".equals(request.getParameter("error"))) { %>
            <div class="message message-error">
                Invalid email or password. Please try again.
            </div>
        <% } %>

        <% if ("true".equals(request.getParameter("registered"))) { %>
            <div class="message message-success">
                Registration successful! You can now log in.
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
                <input type="email" id="email" name="email"
                       placeholder="Enter your email" required>
            </div>

            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password"
                       placeholder="Enter your password" required>
            </div>

            <button type="submit" class="btn btn-full">
                Login to Account
            </button>

        </form>

        <p style="text-align:center; margin-top:22px; font-size:13px;">
            Don't have an account?
            <a href="${pageContext.request.contextPath}/register.jsp"
               style="color:#3978c5; font-weight:600;">
                Register Now
            </a>
        </p>

    </div>
</div>

<footer class="footer">
    © 2026 JobShare. Find opportunities. Share shifts.
</footer>

</body>
</html>
