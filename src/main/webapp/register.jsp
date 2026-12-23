<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account | JobShare</title>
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
        <a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-sm">Sign In</a>
    </div>
</nav>

<div class="auth-wrapper">
    <div class="auth-card" style="max-width:1020px;">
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

                <h2>Join the two-shift hiring platform.</h2>
                <p>Create your account in under a minute. Registration runs inside an atomic MySQL transaction across user and profile tables.</p>

                <div class="auth-feature-list">
                    <div class="auth-feature-item">
                        <span class="check-circle">&#10003;</span>
                        <span>Job Seekers get shift-matched recommendations</span>
                    </div>
                    <div class="auth-feature-item">
                        <span class="check-circle">&#10003;</span>
                        <span>Employers manage jobs &amp; review applicants</span>
                    </div>
                    <div class="auth-feature-item">
                        <span class="check-circle">&#10003;</span>
                        <span>Duplicate email &amp; input validation built in</span>
                    </div>
                </div>
            </div>

            <div class="auth-mini-card">
                <strong style="color:#fff; display:block; margin-bottom:2px;">Atomic Registration</strong>
                Both your <code>users</code> account and role profile are created together or rolled back safely.
            </div>
        </div>

        <div class="auth-form-panel">
            <h1>Create Account</h1>
            <p class="auth-subtitle">Select your role and complete your profile to get started.</p>

            <% String err = request.getParameter("error"); %>
            <% if ("empty".equals(err)) { %>
                <div class="message message-error">Please fill in all required fields.</div>
            <% } else if ("email".equals(err)) { %>
                <div class="message message-error">Please enter a valid email address.</div>
            <% } else if ("password".equals(err)) { %>
                <div class="message message-error">Password must be at least 8 characters long.</div>
            <% } else if ("duplicate".equals(err)) { %>
                <div class="message message-error">An account with this email already exists. Please sign in instead.</div>
            <% } else if ("company".equals(err)) { %>
                <div class="message message-error">Please provide a valid company name and a 10 to 15 digit contact number.</div>
            <% } else if ("profile".equals(err)) { %>
                <div class="message message-error">Please provide your skills, qualification, and select a preferred shift.</div>
            <% } else if ("role".equals(err)) { %>
                <div class="message message-error">Please select a valid account type (Job Seeker or Employer).</div>
            <% } else if ("true".equals(err)) { %>
                <div class="message message-error">Registration failed. Please check your details and try again.</div>
            <% } %>

            <form action="${pageContext.request.contextPath}/register" method="post">

                <div class="form-group">
                    <label>Choose Account Type</label>
                    <div class="role-picker">
                        <button type="button" class="role-option" id="pickSeeker">
                            <strong>Job Seeker</strong>
                            <span>Browse shifts &amp; apply for jobs</span>
                        </button>
                        <button type="button" class="role-option" id="pickEmployer">
                            <strong>Employer</strong>
                            <span>Post jobs &amp; review applicants</span>
                        </button>
                    </div>
                    <select id="role" name="role" required style="display:none;">
                        <option value="">Select account type</option>
                        <option value="seeker">Job Seeker</option>
                        <option value="employer">Employer</option>
                    </select>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="name">Full Name</label>
                        <input type="text" id="name" name="name" placeholder="Your full name" required>
                    </div>
                    <div class="form-group">
                        <label for="email">Email Address</label>
                        <input type="email" id="email" name="email" placeholder="you@example.com" required>
                    </div>
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password"
                           placeholder="Create a strong password (min. 8 characters)"
                           required minlength="8">
                    <p class="form-hint">Minimum 8 characters. Stored using PBKDF2 hashing.</p>
                </div>

                <!-- Employer fields -->
                <div id="employerFields" style="display:none;">
                    <div class="form-section-title">Company Details</div>

                    <div class="form-row">
                        <div class="form-group">
                            <label for="companyName">Company Name</label>
                            <input type="text" id="companyName" name="companyName" placeholder="Tech Solutions Pvt Ltd">
                        </div>
                        <div class="form-group">
                            <label for="contactNumber">Contact Number</label>
                            <input type="tel" id="contactNumber" name="contactNumber"
                                   placeholder="10-15 digits" pattern="[0-9]{10,15}">
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="companyDescription">Company Description</label>
                        <textarea id="companyDescription" name="companyDescription"
                                  placeholder="Briefly describe your company and hiring focus"></textarea>
                    </div>
                </div>

                <!-- Job seeker fields -->
                <div id="seekerFields" style="display:none;">
                    <div class="form-section-title">Job Seeker Profile</div>

                    <div class="form-row">
                        <div class="form-group">
                            <label for="qualification">Qualification</label>
                            <input type="text" id="qualification" name="qualification" placeholder="e.g. B.E. Computer Science">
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

                    <div class="form-group">
                        <label for="skills">Skills</label>
                        <textarea id="skills" name="skills" placeholder="e.g. Java, SQL, HTML, Communication"></textarea>
                    </div>
                </div>

                <button type="submit" class="btn btn-full btn-lg" style="margin-top:8px;">
                    Create Account
                </button>
            </form>

            <p class="auth-footer-link">
                Already have an account?
                <a href="${pageContext.request.contextPath}/login.jsp">Sign In</a>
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

<script>
    const roleSelect = document.getElementById("role");
    const pickSeeker = document.getElementById("pickSeeker");
    const pickEmployer = document.getElementById("pickEmployer");
    const employerFields = document.getElementById("employerFields");
    const seekerFields = document.getElementById("seekerFields");

    function updateRegistrationFields(roleValue) {
        if (roleValue) {
            roleSelect.value = roleValue;
        }
        const role = roleSelect.value;
        const isEmployer = role === "employer";
        const isSeeker = role === "seeker";

        pickSeeker.classList.toggle("selected", isSeeker);
        pickEmployer.classList.toggle("selected", isEmployer);

        employerFields.style.display = isEmployer ? "block" : "none";
        seekerFields.style.display = isSeeker ? "block" : "none";

        document.getElementById("companyName").required = isEmployer;
        document.getElementById("contactNumber").required = isEmployer;
        document.getElementById("skills").required = isSeeker;
        document.getElementById("qualification").required = isSeeker;
        document.getElementById("preferredShift").required = isSeeker;
    }

    pickSeeker.addEventListener("click", () => updateRegistrationFields("seeker"));
    pickEmployer.addEventListener("click", () => updateRegistrationFields("employer"));
    roleSelect.addEventListener("change", () => updateRegistrationFields());
    updateRegistrationFields("seeker");
</script>

</body>
</html>
