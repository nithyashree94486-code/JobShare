# JobShare — Two-Shift Job Sharing Platform

**JobShare** is a Java web application built around a normalized **MySQL 8** relational database that connects employers and job seekers through **two-shift job opportunities** (First Shift and Second Shift). Each job posting defines two distinct daily shifts so two candidates can share a full-day role according to their schedules.

> **Live Application:** [https://jobshare-production.up.railway.app](https://jobshare-production.up.railway.app)  
> **GitHub Repository:** [https://github.com/nithyashree94486-code/JobShare](https://github.com/nithyashree94486-code/JobShare)  
> **Detailed DBMS Documentation & Viva Guide:** [`DBMS_DOCUMENTATION.md`](DBMS_DOCUMENTATION.md)

---

## Project Overview & Problem Statement

Many students, part-time workers, and flexible job seekers cannot commit to a rigid full-day schedule, while employers still need full-day coverage for operational and technical roles.

JobShare solves this by modeling every job with **First Shift** and **Second Shift** schedules in a relational database:
- Employers post a role once with both shift windows, salary per shift, and location.
- Job seekers specify their preferred shift (`first`, `second`, or `either`) and receive shift-match indicators while browsing.
- Every application, status transition, and ownership check is backed directly by MySQL constraints, views, stored procedures, transactions, and triggers.

---

## Features

### Employer Portal
- Register and log in as an employer (creates `users` + `employer_profiles` atomically).
- View live aggregate dashboard statistics from `vw_employer_job_summary` (total jobs, open jobs, applications, accepted/rejected counts, and average shift salary).
- Post two-shift jobs with live card preview and client + server + database `CHECK` validation.
- Close or reopen job postings with ownership verification.
- View candidate applications with joined profile details (`vw_application_details`), accept or reject pending applications via `sp_update_application_status`, and inspect the trigger-recorded audit timeline.

### Job Seeker Portal
- Register and log in as a job seeker (creates `users` + `job_seeker_profiles` atomically).
- View profile details, shift preference recommendation (`ShiftMatchingService`), and application summary counts.
- Browse and filter open jobs by keyword, skill, company, or location using `vw_open_jobs_details`.
- Apply for jobs via transactional stored procedure `sp_apply_for_job` with automatic duplicate prevention.
- Track application status (`pending`, `accepted`, `rejected`) and view the status-change audit timeline on **My Applications**.

### Security & Reliability
- `PBKDF2WithHmacSHA256` password hashing (600,000 iterations, 16-byte random salt) via [`PasswordUtil.java`](src/main/java/com/jobshare/util/PasswordUtil.java).
- Parameterized queries (`PreparedStatement` and `CallableStatement`) to prevent SQL injection.
- HTML output escaping via [`HtmlUtil.java`](src/main/java/com/jobshare/util/HtmlUtil.java) to prevent XSS.
- Session-based role and record-ownership checks in all protected servlets.
- Clean JDBC driver deregistration on shutdown via [`AppCleanupListener.java`](src/main/java/com/jobshare/util/AppCleanupListener.java).

---

## Technology Stack

| Layer | Technology |
|---|---|
| **Backend** | Java 21, Jakarta Servlets 6.0, JSP |
| **Database Connectivity** | JDBC (`mysql-connector-j` 8.4.0) |
| **Database** | MySQL 8 (local `8.0.46`, Railway `8.4.13`) |
| **Frontend** | HTML5, CSS3, Vanilla JavaScript (responsive split-screen & dashboard UI) |
| **Server & Build** | Apache Tomcat 10.1, Apache Maven 3.9 |
| **Deployment** | Docker (multi-stage Maven + Tomcat 10.1 image) on Railway |

---

## DBMS Concepts Implemented

| Concept | Implementation in JobShare |
|---|---|
| **Relational Design (3NF)** | `users` base table specialized into 1:1 `employer_profiles` and `job_seeker_profiles`; `jobs` (1:N from employers); `applications` resolves M:N between jobs and seekers; `application_status_history` stores audits |
| **Primary & Foreign Keys** | PK on all 6 tables; FKs with `ON DELETE CASCADE` on profile specializations |
| **Constraints** | `NOT NULL`, `UNIQUE` (`users.email`), composite `UNIQUE (job_id, seeker_id)` on `applications`, `ENUM`, `DEFAULT`, and 4 `CHECK` constraints (`chk_users_email_format`, `chk_jobs_salary_positive`, `chk_jobs_first_shift_valid`, `chk_jobs_second_shift_valid`) |
| **Indexes** | `idx_jobs_status_posted`, `idx_jobs_location`, `idx_applications_seeker_status`, `idx_history_app_changed` |
| **JOINs & Subqueries** | Multi-table `INNER JOIN` / `LEFT JOIN` in views & DAOs; `NOT IN` subquery in `JobDAO.getRecommendedUnappliedJobs()` |
| **Views** | `vw_open_jobs_details`, `vw_application_details`, `vw_employer_job_summary` |
| **Stored Procedures** | `sp_apply_for_job` and `sp_update_application_status` (called via JDBC `CallableStatement`) |
| **Transactions** | Java `setAutoCommit(false)` / `commit()` / `rollback()` in `RegistrationDAO`; SQL `START TRANSACTION` / `COMMIT` / `ROLLBACK` inside stored procedures |
| **Triggers** | `track_application_status` (`AFTER UPDATE ON applications`) automatically logs `old_status` → `new_status` into `application_status_history` |
| **Password Hashing** | `PBKDF2WithHmacSHA256` with per-user random salt stored as `iterations:salt:hash` |

For the ER diagram, full table definitions, sample queries with verified outputs, and viva Q&A, see [`DBMS_DOCUMENTATION.md`](DBMS_DOCUMENTATION.md).

---

## Project Structure

```text
JobShare/
├── database/
│   ├── jobshare_schema.sql          # Full MySQL schema, constraints, indexes, views, trigger, procedures
│   ├── jobshare_enhancements.sql    # Safe, non-destructive migration for an existing local database
│   └── seed_data.sql                # Idempotent seed data (PBKDF2-hashed accounts, jobs, applications)
├── src/
│   └── main/
│       ├── java/com/jobshare/
│       │   ├── dao/                 # ApplicationDAO, JobDAO, RegistrationDAO, UserDAO + interfaces
│       │   ├── exception/           # DatabaseOperationException, DuplicateApplicationException, InvalidLoginException
│       │   ├── model/               # User, Employer, JobSeeker, Job, Application, ApplicationStatusHistory, EmployerStats
│       │   ├── service/             # ShiftMatchingService, ApplicationNotificationTask
│       │   ├── servlet/             # Login, Logout, Registration, Dashboards, Browse/Post/Toggle Job, Apply/View/Update/My Applications, Health
│       │   └── util/                # DatabaseConnection, DatabaseInitializer, DatabaseTest, PasswordUtil, HtmlUtil, AppCleanupListener
│       ├── resources/
│       │   └── db.properties.example # Template for local MySQL credentials (db.properties is gitignored)
│       └── webapp/
│           ├── css/style.css        # Modern responsive design system
│           ├── index.jsp            # Landing page with two-shift showcase
│           ├── login.jsp            # Split-screen sign-in page
│           ├── register.jsp         # Split-screen registration with role picker
│           ├── employer-dashboard.jsp
│           ├── post-job.jsp         # Two-column job posting form with live preview
│           ├── applications.jsp     # Applicant review table & trigger audit timeline
│           ├── seeker-dashboard.jsp
│           ├── jobs.jsp             # Search & filter open jobs
│           └── my-applications.jsp  # Application tracker & status history timeline
├── DBMS_DOCUMENTATION.md            # Complete DBMS report & viva preparation guide
├── Dockerfile                       # Multi-stage Maven build + Tomcat 10.1 runtime
├── pom.xml                          # Maven WAR configuration (Java 21)
└── README.md
```

---

## Local Setup & Running

### Prerequisites
- Java JDK 21
- Apache Maven 3.9+
- MySQL Server 8.0+
- Apache Tomcat 10.1+

### Steps
1. **Clone the repository:**
   ```bash
   git clone https://github.com/nithyashree94486-code/JobShare.git
   cd JobShare
   ```

2. **Create and populate the local MySQL database:**
   ```bash
   mysql -u root -p < database/jobshare_schema.sql
   mysql -u root -p jobshare_db < database/seed_data.sql
   ```
   *(If you already have an existing `jobshare_db` with tables and data, run `database/jobshare_enhancements.sql` instead of `jobshare_schema.sql`.)*

3. **Configure local database credentials:**
   Copy [`src/main/resources/db.properties.example`](src/main/resources/db.properties.example) to `src/main/resources/db.properties` and set your local MySQL password.  
   `src/main/resources/db.properties` is excluded by `.gitignore` and must never be committed.

4. **Build the WAR:**
   ```bash
   mvn clean package -DskipTests
   ```

5. **Deploy to Tomcat 10.1:**
   Copy `target/JobShare.war` into Tomcat's `webapps/` folder and start Tomcat:
   ```text
   http://localhost:8080/JobShare/
   ```

---

## Railway Deployment Architecture

JobShare is deployed to **Railway** using the repository's [`Dockerfile`](Dockerfile):
1. **Build stage:** `maven:3.9.9-eclipse-temurin-21` compiles the project and packages `target/JobShare.war`.
2. **Runtime stage:** `tomcat:10.1-jdk21-temurin` removes default webapps and deploys the WAR as `ROOT.war` on port `8080`.
3. **Database connection:** [`DatabaseConnection.java`](src/main/java/com/jobshare/util/DatabaseConnection.java) detects Railway environment variables automatically and fails fast with a clear message if `RAILWAY_ENVIRONMENT` is set without MySQL credentials (never silently falling back to `db.properties`).

### Automatic Database Initialization (`DatabaseInitializer.java`)
On application startup, [`DatabaseInitializer.java`](src/main/java/com/jobshare/util/DatabaseInitializer.java) (a Jakarta `@WebListener`) runs safely and idempotently against the active database connection:
- Creates any missing tables (`CREATE TABLE IF NOT EXISTS`) with foreign keys and `CHECK` constraints.
- Creates missing indexes, reporting views (`CREATE OR REPLACE VIEW`), the `track_application_status` trigger, and both transactional stored procedures (`sp_apply_for_job`, `sp_update_application_status`).
- Inserts initial sample accounts, jobs, and applications only when missing (`INSERT IGNORE` / `NOT EXISTS`) using PBKDF2-hashed passwords.
- Never drops, truncates, deletes, or overwrites existing records.

### Required Railway Environment Variables
Configure these as **reference variables** from your Railway MySQL service on the `JobShare` web service (do not commit actual values):

| Variable | Purpose |
|---|---|
| `MYSQLHOST` | MySQL server hostname |
| `MYSQLPORT` | MySQL server port (defaults to `3306` if omitted) |
| `MYSQLDATABASE` | Target database name (e.g., `railway`) |
| `MYSQLUSER` | Database username |
| `MYSQLPASSWORD` | Database password |

*(Alternative formats `MYSQL_URL`, `DATABASE_URL`, and underscore variants `MYSQL_HOST` / `MYSQL_DATABASE` / `MYSQL_USER` / `MYSQL_PASSWORD` are also supported by `DatabaseConnection.java`.)*

### Health Check Endpoint
`GET /health` ([`HealthServlet.java`](src/main/java/com/jobshare/servlet/HealthServlet.java)) reports configuration mode, variable presence (`SET`/`UNSET`, never values), database connectivity, tables, views, row counts, stored procedures, and triggers.

---

## Testing & Verification

- **Local E2E test suite:** Verified `33 passed, 0 failed` across landing/auth pages, legacy + new PBKDF2 logins, employer & seeker registration, duplicate email prevention, job posting, search/filtering, job application (`sp_apply_for_job`), duplicate application prevention, status updates (`sp_update_application_status`), trigger audit logging (`application_status_history`), `CHECK` constraints, and job close/reopen toggle.
- **Seed idempotency check:** Ran [`database/seed_data.sql`](database/seed_data.sql) twice consecutively against local MySQL with identical row counts and zero duplicate records (`19 passed, 0 failed` across all seeded employer & seeker flows).
- **Live Railway verification:** Verified `https://jobshare-production.up.railway.app` (`26 passed, 0 failed`) including `/health` (`connection: OK`, MySQL `8.4.13`, 6 tables, 3 views, 2 stored procedures, 1 trigger, 6 users, 6 jobs, 5 applications, 3 audit entries), all 6 seeded logins, dashboards, Browse Jobs, applicant views, My Applications, and duplicate application prevention.

---

## Future Scope

- Email notifications when applications are submitted or reviewed.
- Resume/CV file upload and employer download support.
- Pagination and advanced filtering (salary range, shift type) on job listings.
- Dedicated admin analytics dashboard and user profile editing pages.
- Restricting or removing the `/health` schema summary endpoint for stricter production hardening.

---

**Academic Project — Second-Year B.E. Computer Science & Engineering (DBMS)**
