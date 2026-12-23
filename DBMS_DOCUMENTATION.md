# JobShare — DBMS Project Documentation

**Course:** Second-Year B.E. Computer Science & Engineering — Database Management Systems (DBMS)  
**Database:** MySQL 8.0 (`jobshare_db`)  
**Application Layer:** Java 21, Jakarta Servlets & JSP, JDBC, Maven, Apache Tomcat 10.1

---

## 1. Project Overview

**JobShare** is a relational database-backed job-sharing platform designed around **two-shift jobs** (First Shift and Second Shift). Each job posting defines two separate working shifts so two candidates can share a single full-day role.

The project's primary academic focus is **MySQL relational database design and DBMS concepts**:
- Normalized relational schema (Third Normal Form / 3NF)
- Primary keys, foreign keys, and referential integrity (`ON DELETE CASCADE` on profile specializations)
- `NOT NULL`, `UNIQUE`, composite `UNIQUE`, `DEFAULT`, `ENUM`, and `CHECK` constraints
- Multi-table `INNER JOIN` and `LEFT JOIN` queries
- Aggregate functions (`COUNT`, `AVG`, `SUM`, `COALESCE`) with `GROUP BY`
- Subqueries (`NOT IN`) for finding unapplied job openings
- Reporting Views (`vw_open_jobs_details`, `vw_application_details`, `vw_employer_job_summary`)
- Indexes on frequently queried and joined columns
- Stored Procedures with explicit transaction management (`START TRANSACTION`, `COMMIT`, `ROLLBACK`)
- Trigger-based automatic audit logging (`track_application_status` -> `application_status_history`)

---

## 2. System Modules

| Module | Role | Key Features |
|---|---|---|
| **Authentication & Registration** | Both | Transactional registration across `users` + profile table, PBKDF2 password hashing, email normalization, role-based login & logout |
| **Employer Dashboard** | Employer | Company profile, aggregate stats from `vw_employer_job_summary`, posted jobs with applicant counts, close/reopen job toggle |
| **Job Posting** | Employer | Create two-shift jobs validated in both Java and MySQL `CHECK` constraints |
| **Application Management** | Employer | View applicants with full joined profile details (`vw_application_details`), accept/reject via `sp_update_application_status`, view trigger audit log |
| **Job Seeker Dashboard** | Job Seeker | Profile summary, shift recommendation (`ShiftMatchingService`), application status stats, recent applications, shift-matched open jobs |
| **Job Search & Apply** | Job Seeker | Search open jobs by keyword/company/location (`vw_open_jobs_details`), apply via `sp_apply_for_job`, duplicate application prevention |
| **My Applications & History** | Job Seeker | Track status (`pending`, `accepted`, `rejected`) and view status-change audit history |

---

## 3. Database Schema & Table Descriptions

Schema scripts are stored in:
- Complete reference schema: [`database/jobshare_schema.sql`](database/jobshare_schema.sql)
- Non-destructive migration for existing `jobshare_db`: [`database/jobshare_enhancements.sql`](database/jobshare_enhancements.sql)

### 3.1 `users`
Stores login credentials and role for every user (base entity for specialization).

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| `user_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique user identifier |
| `name` | `VARCHAR(100)` | `NOT NULL` | Full name |
| `email` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE`, `CHECK` | Login email (unique across platform) |
| `password` | `VARCHAR(255)` | `NOT NULL` | `PBKDF2WithHmacSHA256` hash (`iterations:salt:hash`) |
| `role` | `ENUM('employer','seeker')` | `NOT NULL` | Discriminator for profile specialization |
| `created_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Account creation timestamp |

### 3.2 `employer_profiles`
1-to-1 specialization of `users` for employers.

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| `employer_id` | `INT` | `PRIMARY KEY`, `FK -> users(user_id) ON DELETE CASCADE` | References the employer user |
| `company_name` | `VARCHAR(150)` | `NOT NULL` | Hiring company name |
| `company_description` | `TEXT` | Nullable | About the company |
| `contact_number` | `VARCHAR(15)` | Nullable | Employer phone number |

### 3.3 `job_seeker_profiles`
1-to-1 specialization of `users` for job seekers.

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| `seeker_id` | `INT` | `PRIMARY KEY`, `FK -> users(user_id) ON DELETE CASCADE` | References the seeker user |
| `skills` | `TEXT` | Nullable | Candidate skills |
| `qualification` | `VARCHAR(150)` | Nullable | Highest qualification |
| `preferred_shift` | `ENUM('first','second','either')` | `NOT NULL` | Shift preference for matching |

### 3.4 `jobs`
Stores two-shift job openings posted by employers.

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| `job_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique job identifier |
| `employer_id` | `INT` | `NOT NULL`, `FK -> employer_profiles(employer_id)` | Owner employer |
| `job_title` | `VARCHAR(150)` | `NOT NULL` | Job title |
| `job_description` | `TEXT` | Nullable | Job responsibilities & skills |
| `location` | `VARCHAR(150)` | Nullable | Work location |
| `salary` | `DECIMAL(10,2)` | `CHECK (salary > 0)` | Salary offered per shift |
| `first_shift_start` | `TIME` | `NOT NULL` | First shift start time |
| `first_shift_end` | `TIME` | `NOT NULL`, `CHECK (> start)` | First shift end time |
| `second_shift_start` | `TIME` | `NOT NULL` | Second shift start time |
| `second_shift_end` | `TIME` | `NOT NULL`, `CHECK (> start)` | Second shift end time |
| `status` | `ENUM('open','closed')` | `DEFAULT 'open'` | Whether accepting applications |
| `posted_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Posting timestamp |

### 3.5 `applications`
Associative table resolving the **many-to-many (M:N)** relationship between `jobs` and `job_seeker_profiles`.

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| `application_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique application identifier |
| `job_id` | `INT` | `NOT NULL`, `FK -> jobs(job_id)` | Job applied to |
| `seeker_id` | `INT` | `NOT NULL`, `FK -> job_seeker_profiles(seeker_id)` | Applying job seeker |
| `application_status` | `ENUM('pending','accepted','rejected')` | `DEFAULT 'pending'` | Current review status |
| `applied_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Application timestamp |

> **Composite Unique Constraint:** `UNIQUE KEY job_id (job_id, seeker_id)` enforces at the database level that a job seeker can apply to the same job only once.

### 3.6 `application_status_history`
Audit trail populated automatically by the `track_application_status` trigger.

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| `history_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique history entry |
| `application_id` | `INT` | `NOT NULL`, `FK -> applications(application_id)` | Related application |
| `old_status` | `VARCHAR(20)` | Nullable | Status before update |
| `new_status` | `VARCHAR(20)` | Nullable | Status after update |
| `changed_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Timestamp of change |

---

## 4. ER Relationships

```mermaid
erDiagram
    USERS ||--o| EMPLOYER_PROFILES : "1:1 (employer)"
    USERS ||--o| JOB_SEEKER_PROFILES : "1:1 (seeker)"
    EMPLOYER_PROFILES ||--o{ JOBS : "1:N posts"
    JOBS ||--o{ APPLICATIONS : "1:N receives"
    JOB_SEEKER_PROFILES ||--o{ APPLICATIONS : "1:N submits"
    APPLICATIONS ||--o{ APPLICATION_STATUS_HISTORY : "1:N audits"

    USERS {
        int user_id PK
        varchar name
        varchar email UK
        varchar password
        enum role
        timestamp created_at
    }

    EMPLOYER_PROFILES {
        int employer_id PK,FK
        varchar company_name
        text company_description
        varchar contact_number
    }

    JOB_SEEKER_PROFILES {
        int seeker_id PK,FK
        text skills
        varchar qualification
        enum preferred_shift
    }

    JOBS {
        int job_id PK
        int employer_id FK
        varchar job_title
        varchar location
        decimal salary
        time first_shift_start
        time first_shift_end
        time second_shift_start
        time second_shift_end
        enum status
        timestamp posted_at
    }

    APPLICATIONS {
        int application_id PK
        int job_id FK
        int seeker_id FK
        enum application_status
        timestamp applied_at
    }

    APPLICATION_STATUS_HISTORY {
        int history_id PK
        int application_id FK
        varchar old_status
        varchar new_status
        timestamp changed_at
    }
```

---

## 5. Constraints Summary

| Type | Table | Constraint / Column | Purpose |
|---|---|---|---|
| **PRIMARY KEY** | All 6 tables | `user_id`, `employer_id`, `seeker_id`, `job_id`, `application_id`, `history_id` | Uniquely identifies every row |
| **FOREIGN KEY** | `employer_profiles`, `job_seeker_profiles` | `-> users(user_id) ON DELETE CASCADE` | Prevents orphan profiles |
| **FOREIGN KEY** | `jobs`, `applications`, `application_status_history` | `-> parent PKs` | Maintains referential integrity |
| **UNIQUE** | `users` | `email` | Prevents duplicate user accounts |
| **Composite UNIQUE** | `applications` | `(job_id, seeker_id)` | Prevents duplicate job applications |
| **CHECK** | `users` | `chk_users_email_format` (`email LIKE '%_@_%._%'`) | Ensures valid email structure |
| **CHECK** | `jobs` | `chk_jobs_salary_positive` (`salary > 0`) | Prevents zero or negative salary |
| **CHECK** | `jobs` | `chk_jobs_first_shift_valid` (`first_shift_end > first_shift_start`) | Ensures valid first shift range |
| **CHECK** | `jobs` | `chk_jobs_second_shift_valid` (`second_shift_end > second_shift_start`) | Ensures valid second shift range |
| **DEFAULT** | `jobs`, `applications`, timestamps | `'open'`, `'pending'`, `CURRENT_TIMESTAMP` | Sensible initial values |
| **ENUM** | `users`, `job_seeker_profiles`, `jobs`, `applications` | `role`, `preferred_shift`, `status`, `application_status` | Restricts column domains |

---

## 6. Views, Indexes, Stored Procedures & Triggers

### 6.1 Views
1. **`vw_open_jobs_details`**: Joins `jobs`, `employer_profiles`, `users`, and `LEFT JOIN applications` with `COUNT(a.application_id)` to list open jobs with company info and applicant counts. Used by `JobDAO.getAllOpenJobs()`, `searchOpenJobs()`, and `getRecommendedUnappliedJobs()`.
2. **`vw_application_details`**: 5-table `INNER JOIN` across `applications`, `jobs`, `employer_profiles`, `job_seeker_profiles`, and `users` so both employers (applicant details) and job seekers (job/company details) get complete relational records.
3. **`vw_employer_job_summary`**: Aggregates per-employer metrics using `LEFT JOIN`, `COUNT(DISTINCT ...)`, `ROUND(AVG(j.salary), 2)`, and conditional `SUM(CASE ...)` with `GROUP BY`. Powers the Employer Dashboard stats cards.

### 6.2 Indexes
| Index | Table | Columns | Purpose |
|---|---|---|---|
| `idx_jobs_status_posted` | `jobs` | `(status, posted_at DESC)` | Speeds up open job listings ordered by newest first |
| `idx_jobs_location` | `jobs` | `(location)` | Speeds up location filtering in job search |
| `idx_applications_seeker_status` | `applications` | `(seeker_id, application_status)` | Speeds up seeker application tracking & status counts |
| `idx_history_app_changed` | `application_status_history` | `(application_id, changed_at)` | Speeds up audit log lookups |

### 6.3 Stored Procedures (with Transaction Handling)
1. **`sp_apply_for_job(IN p_job_id, IN p_seeker_id, OUT p_result)`**:
   - Uses `START TRANSACTION`, `EXIT HANDLER FOR SQLEXCEPTION` (`ROLLBACK`), and `COMMIT`.
   - Validates the job exists and is `'open'`, the seeker exists, and no duplicate `(job_id, seeker_id)` row exists before inserting.
   - Called from `ApplicationDAO.applyForJob(...)` via JDBC `CallableStatement`.
2. **`sp_update_application_status(IN p_application_id, IN p_employer_id, IN p_new_status, OUT p_result)`**:
   - Uses `START TRANSACTION` / `COMMIT` / `ROLLBACK`.
   - Verifies employer ownership with an `INNER JOIN` between `applications` and `jobs`, checks that the current status is `'pending'`, and updates `application_status` (automatically firing `track_application_status`).
   - Called from `ApplicationDAO.updateApplicationStatus(...)` via JDBC `CallableStatement`.

### 6.4 Trigger (Preserved)
- **`track_application_status`** (`AFTER UPDATE ON applications FOR EACH ROW`):
  ```sql
  IF OLD.application_status <> NEW.application_status THEN
      INSERT INTO application_status_history (application_id, old_status, new_status)
      VALUES (OLD.application_id, OLD.application_status, NEW.application_status);
  END IF;
  ```

---

## 7. Transaction Handling

Transactions are used in **both** the Java layer and the MySQL layer to preserve **ACID** properties:
1. **Registration (`RegistrationDAO.java`)**:
   - Sets `connection.setAutoCommit(false)`.
   - Inserts into `users` and retrieves generated `user_id`, then inserts into `employer_profiles` or `job_seeker_profiles`.
   - Calls `connection.commit()` only when both inserts succeed; otherwise `connection.rollback()`. Prevents partial accounts with no profile row.
2. **Job Application (`sp_apply_for_job`)**:
   - Runs validation checks and `INSERT INTO applications` atomically inside `START TRANSACTION ... COMMIT`.
3. **Status Update (`sp_update_application_status` + trigger)**:
   - Ownership check + `UPDATE applications` + trigger `INSERT INTO application_status_history` all commit or roll back together atomically.

---

## 8. Sample SQL Queries & Verified Outputs (from `jobshare_db`)

### Query 1: Open Jobs with Company Info & Applicant Count (`vw_open_jobs_details`)
```sql
SELECT job_id, company_name, job_title, location, salary, applicant_count
FROM vw_open_jobs_details;
```
**Output:**
```text
job_id: 1 | company_name: Innovamax | job_title: Software Developer intern
location: Bengaluru | salary: 15000.00 | applicant_count: 2
```

### Query 2: Multi-Table JOIN Across Applications, Jobs & Users (`vw_application_details`)
```sql
SELECT application_id, job_title, company_name, seeker_name, seeker_qualification, application_status
FROM vw_application_details;
```
**Output:**
```text
+----------------+---------------------------+--------------+-----------------+------------------------+--------------------+
| application_id | job_title                 | company_name | seeker_name     | seeker_qualification   | application_status |
+----------------+---------------------------+--------------+-----------------+------------------------+--------------------+
|              1 | Software Developer intern | Innovamax    | Nithyashree H L | B.E , Computer science | accepted           |
|              3 | Software Developer intern | Innovamax    | Uday            | B.E.                   | pending            |
+----------------+---------------------------+--------------+-----------------+------------------------+--------------------+
```

### Query 3: Aggregates (`COUNT`, `AVG`, `SUM`, `GROUP BY`) (`vw_employer_job_summary`)
```sql
SELECT * FROM vw_employer_job_summary;
```
**Output:**
```text
+-------------+----------------+------------+-----------+------------+--------------------+---------------+----------------+----------------+
| employer_id | company_name   | total_jobs | open_jobs | avg_salary | total_applications | pending_count | accepted_count | rejected_count |
+-------------+----------------+------------+-----------+------------+--------------------+---------------+----------------+----------------+
|           2 | Innovamax      |          1 |         1 |   15000.00 |                  2 |             1 |              1 |              0 |
|           3 | Tech Solutions |          0 |         0 |       NULL |                  0 |             0 |              0 |              0 |
|           4 | Bright Careers |          0 |         0 |       NULL |                  0 |             0 |              0 |              0 |
+-------------+----------------+------------+-----------+------------+--------------------+---------------+----------------+----------------+
```

### Query 4: Subquery — Open Jobs a Seeker Has Not Applied To Yet
```sql
SELECT job_id, job_title, location, salary
FROM vw_open_jobs_details
WHERE job_id NOT IN (
    SELECT job_id FROM applications WHERE seeker_id = 5
);
```
**Output:**
```text
+--------+---------------------------+-----------+----------+
| job_id | job_title                 | location  | salary   |
+--------+---------------------------+-----------+----------+
|      1 | Software Developer intern | Bengaluru | 15000.00 |
+--------+---------------------------+-----------+----------+
```

---

## 9. How the Complete Application Works

1. **Request Flow:** Browser -> JSP/Form -> Jakarta Servlet (`@WebServlet`) -> DAO (`PreparedStatement` / `CallableStatement`) -> MySQL (`jobshare_db`) -> Request Attributes -> Forward/Redirect to JSP.
2. **Database Connection:** [DatabaseConnection.java](src/main/java/com/jobshare/util/DatabaseConnection.java) reads cloud env vars (`MYSQLHOST`, `MYSQLPORT`, `MYSQLDATABASE`, `MYSQLUSER`, `MYSQLPASSWORD`) if `MYSQLHOST` is set; otherwise loads `src/main/resources/db.properties` (kept out of Git; template in `db.properties.example`).
3. **Security:** Passwords hashed with `PBKDF2WithHmacSHA256` (600,000 iterations, 16-byte salt), parameterized queries prevent SQL injection, `HtmlUtil.escape()` prevents XSS, and every protected servlet checks session role and record ownership.
4. **Running Locally:**
   ```powershell
   # Build WAR
   mvn clean package -DskipTests
   # Copy target\JobShare.war to C:\tools\apache-tomcat-10.1.62\webapps\
   # Start Tomcat
   C:\tools\apache-tomcat-10.1.62\bin\startup.bat
   # Open in browser:
   http://localhost:8080/JobShare/
   ```

---

## 10. Likely Viva Questions & Answers

1. **Why did you split `users`, `employer_profiles`, and `job_seeker_profiles` instead of using one table?**  
   To avoid `NULL`-heavy columns and achieve normalization (3NF). Common attributes (`user_id`, `name`, `email`, `password`, `role`) live in `users`, while role-specific attributes live in 1-to-1 profile tables linked by `FOREIGN KEY ... ON DELETE CASCADE`.
2. **What kind of relationship exists between `jobs` and `job_seeker_profiles`?**  
   Many-to-Many (M:N): one seeker can apply to many jobs, and one job can receive applications from many seekers. The associative table `applications` resolves it into two 1-to-Many relationships.
3. **How do you prevent duplicate job applications?**  
   Using a **composite `UNIQUE KEY (job_id, seeker_id)`** on `applications` (enforced by MySQL itself) plus validation inside `sp_apply_for_job`.
4. **What is the difference between a View and a Table?**  
   A table physically stores data; a view is a stored virtual query (`vw_open_jobs_details`, `vw_application_details`, `vw_employer_job_summary`) that dynamically reads current data from underlying tables.
5. **Why did you use a Trigger for `application_status_history`?**  
   To guarantee that *every* status change on `applications` (whether from the web app or directly in MySQL Workbench) is automatically audited with `old_status`, `new_status`, and `changed_at` without relying on application code to remember to insert a log row.
6. **What happens if registering an employer succeeds in `users` but fails in `employer_profiles`?**  
   `RegistrationDAO` disables auto-commit (`setAutoCommit(false)`), catches the exception, and calls `connection.rollback()`, ensuring atomicity — no half-created user row is left behind.
7. **Why use `PreparedStatement` and `CallableStatement` instead of string concatenation?**  
   They prevent SQL injection by separating SQL structure from user input, and `CallableStatement` enables calling MySQL stored procedures with `IN` and `OUT` parameters.
8. **How do `CHECK` constraints help in JobShare?**  
   Even if someone bypasses Java validation and inserts directly in SQL, `chk_jobs_salary_positive`, `chk_jobs_first_shift_valid`, `chk_jobs_second_shift_valid`, and `chk_users_email_format` reject invalid data at the database layer.
9. **Which SQL aggregate functions and clauses are demonstrated?**  
   `COUNT`, `AVG`, `SUM` with `CASE WHEN`, `COALESCE`, and `GROUP BY` — used in `vw_employer_job_summary`, `JobDAO.getJobsByEmployer()`, and `ApplicationDAO.getSeekerApplicationSummary()`.
10. **What is the purpose of indexing `jobs(status, posted_at DESC)` and `jobs(location)`?**  
    They speed up the most frequent `WHERE status = 'open'`, `ORDER BY posted_at DESC`, and location search queries without scanning the entire `jobs` table as data grows.
