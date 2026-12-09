
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register | JobShare</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/index.jsp" class="logo">
        Job<span>Share</span>
    </a>
    <div class="nav-links">
        <a href="${pageContext.request.contextPath}/index.jsp">Home</a>
        <a href="${pageContext.request.contextPath}/login.jsp">Login</a>
    </div>
</nav>

<div class="container">
    <div class="card form-card">

        <div class="page-heading">
            <h1>Create Your Account</h1>
            <p>Join JobShare and discover better work opportunities.</p>
        </div>

        <% if ("true".equals(request.getParameter("error"))) { %>
            <div class="message message-error">
                Registration failed. This email may already be registered.
                Please try again.
            </div>
        <% } %>

        <form action="${pageContext.request.contextPath}/register" method="post">

            <div class="form-group">
                <label for="name">Full Name</label>
                <input type="text" id="name" name="name"
                       placeholder="Enter your full name" required>
            </div>

            <div class="form-group">
                <label for="email">Email Address</label>
                <input type="email" id="email" name="email"
                       placeholder="Enter your email" required>
            </div>

            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password"
                       placeholder="Create a password" required minlength="6">
            </div>

            <div class="form-group">
                <label for="role">Register As</label>
                <select id="role" name="role" required>
                    <option value="">Select account type</option>
                    <option value="seeker">Job Seeker</option>
                    <option value="employer">Employer</option>
                </select>
            </div>

            <!-- Employer fields -->
            <div id="employerFields" style="display:none;">

                <h3 style="margin:20px 0 15px; color:#183b66;">
                    Company Details
                </h3>

                <div class="form-group">
                    <label for="companyName">Company Name</label>
                    <input type="text" id="companyName" name="companyName">
                </div>

                <div class="form-group">
                    <label for="companyDescription">Company Description</label>
                    <textarea id="companyDescription"
                              name="companyDescription"
                              placeholder="Tell us about your company"></textarea>
                </div>

                <div class="form-group">
                    <label for="contactNumber">Contact Number</label>
                    <input type="tel" id="contactNumber"
                           name="contactNumber">
                </div>

            </div>

            <!-- Job seeker fields -->
            <div id="seekerFields" style="display:none;">

                <h3 style="margin:20px 0 15px; color:#183b66;">
                    Job Seeker Details
                </h3>

                <div class="form-group">
                    <label for="skills">Skills</label>
                    <textarea id="skills" name="skills"
                              placeholder="Example: Java, SQL, HTML"></textarea>
                </div>

                <div class="form-group">
                    <label for="qualification">Qualification</label>
                    <input type="text" id="qualification"
                           name="qualification"
                           placeholder="Example: B.E. Computer Science">
                </div>

                <div class="form-group">
                    <label for="preferredShift">Preferred Shift</label>
                    <select id="preferredShift" name="preferredShift">
                        <option value="">Select preferred shift</option>
                        <option value="first">First Shift</option>
                        <option value="second">Second Shift</option>
                        <option value="either">Either Shift</option>
                    </select>
                </div>

            </div>

            <button type="submit" class="btn btn-full">
                Create Account
            </button>

        </form>

        <p style="text-align:center; margin-top:22px; font-size:13px;">
            Already have an account?
            <a href="${pageContext.request.contextPath}/login.jsp"
               style="color:#3978c5; font-weight:600;">
                Login
            </a>
        </p>

    </div>
</div>

<footer class="footer">
    © 2026 JobShare. Find opportunities. Share shifts.
</footer>

<script>
    const roleSelect = document.getElementById("role");
    const employerFields = document.getElementById("employerFields");
    const seekerFields = document.getElementById("seekerFields");

    function updateRegistrationFields() {

        const role = roleSelect.value;

        employerFields.style.display =
            role === "employer" ? "block" : "none";

        seekerFields.style.display =
            role === "seeker" ? "block" : "none";

        document.getElementById("companyName").required =
            role === "employer";

        document.getElementById("skills").required =
            role === "seeker";

        document.getElementById("qualification").required =
            role === "seeker";

        document.getElementById("preferredShift").required =
            role === "seeker";
    }

    roleSelect.addEventListener("change", updateRegistrationFields);
</script>

</body>
</html>
