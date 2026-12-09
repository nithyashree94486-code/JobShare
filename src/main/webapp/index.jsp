<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>JobShare | Find Work. Share Shifts.</title>
    <link
      rel="stylesheet"
      href="${pageContext.request.contextPath}/css/style.css"
    />

    <style>
      .hero {
        background: linear-gradient(120deg, #102b4c, #24558a);
        color: white;
        padding: 90px 8%;
        border-radius: 16px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 40px;
      }

      .hero-content {
        max-width: 650px;
      }

      .hero h1 {
        font-size: 45px;
        line-height: 1.2;
        margin-bottom: 20px;
      }

      .hero h1 span {
        color: #8fc5ff;
      }

      .hero p {
        color: #dce8f7;
        font-size: 16px;
        margin-bottom: 30px;
        max-width: 520px;
      }

      .hero-buttons {
        display: flex;
        gap: 14px;
        flex-wrap: wrap;
      }

      .hero .btn {
        background: white;
        color: #183b66;
      }

      .hero .btn-secondary {
        background: transparent;
        color: white;
        border: 1px solid #a9c8eb;
      }

      .hero-side {
        min-width: 230px;
        background: rgba(255, 255, 255, 0.1);
        border: 1px solid rgba(255, 255, 255, 0.18);
        border-radius: 14px;
        padding: 28px;
      }

      .hero-side h3 {
        margin-bottom: 15px;
        font-size: 18px;
      }

      .hero-side p {
        font-size: 13px;
        margin-bottom: 12px;
      }

      .section-heading {
        text-align: center;
        margin: 65px 0 30px;
      }

      .section-heading h2 {
        color: #183b66;
        font-size: 27px;
        margin-bottom: 8px;
      }

      .section-heading p {
        color: #718096;
        font-size: 14px;
      }

      .feature-card h3 {
        color: #183b66;
        margin-bottom: 10px;
        font-size: 17px;
      }

      .feature-card p {
        color: #718096;
        font-size: 13px;
      }

      @media (max-width: 750px) {
        .hero {
          padding: 55px 7%;
          flex-direction: column;
          align-items: flex-start;
        }

        .hero h1 {
          font-size: 34px;
        }

        .hero-side {
          width: 100%;
        }
      }
    </style>
  </head>

  <body>
    <nav class="navbar">
      <a href="${pageContext.request.contextPath}/index.jsp" class="logo">
        Job<span>Share</span>
      </a>

      <div class="nav-links">
        <a href="#features">Features</a>
        <a href="${pageContext.request.contextPath}/login.jsp">Login</a>
        <a href="${pageContext.request.contextPath}/register.jsp" class="btn"
          >Get Started</a
        >
      </div>
    </nav>

    <div class="container">
      <section class="hero">
        <div class="hero-content">
          <h1>
            Find Work.<br />
            <span>Share Shifts.</span>
            Build Your Future.
          </h1>

          <p>
            JobShare connects employers with talented job seekers through
            flexible two-shift job opportunities. Work at a time that suits your
            schedule.
          </p>

          <div class="hero-buttons">
            <a
              href="${pageContext.request.contextPath}/register.jsp"
              class="btn"
              >Create an Account</a
            >

            <a
              href="${pageContext.request.contextPath}/login.jsp"
              class="btn btn-secondary"
              >Login</a
            >
          </div>
        </div>

        <div class="hero-side">
          <h3>How JobShare Works</h3>
          <p>01 &nbsp; Employers post jobs with two shifts.</p>
          <p>02 &nbsp; Job seekers choose their preferred shift.</p>
          <p>03 &nbsp; Both shifts can be covered by suitable candidates.</p>
        </div>
      </section>

      <section id="features">
        <div class="section-heading">
          <h2>Why Choose JobShare?</h2>
          <p>A simple platform designed for flexible work opportunities.</p>
        </div>

        <div class="job-grid">
          <div class="card feature-card">
            <h3>Flexible Shifts</h3>
            <p>
              Find opportunities that match your preferred working hours and
              schedule.
            </p>
          </div>

          <div class="card feature-card">
            <h3>Easy Job Applications</h3>
            <p>
              Browse available jobs and apply directly through your JobShare
              account.
            </p>
          </div>

          <div class="card feature-card">
            <h3>Manage Applications</h3>
            <p>
              Employers can review applications and update their status from one
              place.
            </p>
          </div>
        </div>
      </section>
    </div>

    <footer class="footer">
      © 2026 JobShare. Find opportunities. Share shifts.
    </footer>
  </body>
</html>
