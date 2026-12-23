-- ============================================================================
-- JobShare - Complete Relational Database Schema & DBMS Objects (MySQL 8.0)
-- ============================================================================
-- Demonstrates:
--   1. Primary Keys & Foreign Keys (with ON DELETE CASCADE where appropriate)
--   2. NOT NULL, UNIQUE, DEFAULT, ENUM, and CHECK constraints
--   3. One-to-One (users <-> profiles) & One-to-Many (employer -> jobs -> apps)
--   4. Indexes on frequently searched, filtered, and joined columns
--   5. Views using multi-table JOINs, LEFT JOINs, GROUP BY, COUNT, AVG, SUM
--   6. Stored Procedures with explicit Transaction handling (COMMIT / ROLLBACK)
--   7. Trigger for automatic Application Status History auditing
-- ============================================================================

CREATE DATABASE IF NOT EXISTS jobshare_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE jobshare_db;

-- ----------------------------------------------------------------------------
-- 1. USERS TABLE (Base authentication & role table)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    user_id    INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(100) NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,
    role       ENUM('employer', 'seeker') NOT NULL,
    created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_users_email_format CHECK (email LIKE '%_@_%._%')
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. EMPLOYER PROFILES (1-to-1 specialization of users)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS employer_profiles (
    employer_id         INT PRIMARY KEY,
    company_name        VARCHAR(150) NOT NULL,
    company_description TEXT,
    contact_number      VARCHAR(15),
    CONSTRAINT employer_profiles_ibfk_1
        FOREIGN KEY (employer_id) REFERENCES users (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. JOB SEEKER PROFILES (1-to-1 specialization of users)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS job_seeker_profiles (
    seeker_id       INT PRIMARY KEY,
    skills          TEXT,
    qualification   VARCHAR(150),
    preferred_shift ENUM('first', 'second', 'either') NOT NULL,
    CONSTRAINT job_seeker_profiles_ibfk_1
        FOREIGN KEY (seeker_id) REFERENCES users (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. JOBS TABLE (1-to-Many with employer_profiles)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS jobs (
    job_id             INT AUTO_INCREMENT PRIMARY KEY,
    employer_id        INT NOT NULL,
    job_title          VARCHAR(150) NOT NULL,
    job_description    TEXT,
    location           VARCHAR(150),
    salary             DECIMAL(10, 2),
    first_shift_start  TIME NOT NULL,
    first_shift_end    TIME NOT NULL,
    second_shift_start TIME NOT NULL,
    second_shift_end   TIME NOT NULL,
    status             ENUM('open', 'closed') DEFAULT 'open',
    posted_at          TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT jobs_ibfk_1
        FOREIGN KEY (employer_id) REFERENCES employer_profiles (employer_id),
    CONSTRAINT chk_jobs_salary_positive CHECK (salary > 0),
    CONSTRAINT chk_jobs_first_shift_valid CHECK (first_shift_end > first_shift_start),
    CONSTRAINT chk_jobs_second_shift_valid CHECK (second_shift_end > second_shift_start)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. APPLICATIONS TABLE (Resolves M:N between jobs and job_seeker_profiles)
--    Composite UNIQUE (job_id, seeker_id) prevents duplicate applications.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS applications (
    application_id     INT AUTO_INCREMENT PRIMARY KEY,
    job_id             INT NOT NULL,
    seeker_id          INT NOT NULL,
    application_status ENUM('pending', 'accepted', 'rejected') DEFAULT 'pending',
    applied_at         TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY job_id (job_id, seeker_id),
    CONSTRAINT applications_ibfk_1
        FOREIGN KEY (job_id) REFERENCES jobs (job_id),
    CONSTRAINT applications_ibfk_2
        FOREIGN KEY (seeker_id) REFERENCES job_seeker_profiles (seeker_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. APPLICATION STATUS HISTORY TABLE (Audit trail populated by Trigger)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS application_status_history (
    history_id     INT AUTO_INCREMENT PRIMARY KEY,
    application_id INT NOT NULL,
    old_status     VARCHAR(20),
    new_status     VARCHAR(20),
    changed_at     TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT application_status_history_ibfk_1
        FOREIGN KEY (application_id) REFERENCES applications (application_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. INDEXES (Optimize search, filtering, and foreign-key lookups)
-- ----------------------------------------------------------------------------
CREATE INDEX idx_jobs_status_posted ON jobs (status, posted_at DESC);
CREATE INDEX idx_jobs_location ON jobs (location);
CREATE INDEX idx_applications_seeker_status ON applications (seeker_id, application_status);
CREATE INDEX idx_history_app_changed ON application_status_history (application_id, changed_at);

-- ----------------------------------------------------------------------------
-- 8. VIEWS (Reusable JOIN & Aggregate reporting queries)
-- ----------------------------------------------------------------------------

-- View 1: Open jobs with employer company info & total applicant count
CREATE OR REPLACE VIEW vw_open_jobs_details AS
SELECT
    j.job_id,
    j.employer_id,
    ep.company_name,
    u.name AS employer_name,
    ep.contact_number,
    j.job_title,
    j.job_description,
    j.location,
    j.salary,
    j.first_shift_start,
    j.first_shift_end,
    j.second_shift_start,
    j.second_shift_end,
    j.status,
    j.posted_at,
    COUNT(a.application_id) AS applicant_count
FROM jobs j
INNER JOIN employer_profiles ep ON j.employer_id = ep.employer_id
INNER JOIN users u ON ep.employer_id = u.user_id
LEFT JOIN applications a ON j.job_id = a.job_id
WHERE j.status = 'open'
GROUP BY
    j.job_id, j.employer_id, ep.company_name, u.name, ep.contact_number,
    j.job_title, j.job_description, j.location, j.salary,
    j.first_shift_start, j.first_shift_end,
    j.second_shift_start, j.second_shift_end,
    j.status, j.posted_at;

-- View 2: Full relational application details (for both employers & seekers)
CREATE OR REPLACE VIEW vw_application_details AS
SELECT
    a.application_id,
    a.job_id,
    a.seeker_id,
    a.application_status,
    a.applied_at,
    j.employer_id,
    j.job_title,
    j.location,
    j.salary,
    j.first_shift_start,
    j.first_shift_end,
    j.second_shift_start,
    j.second_shift_end,
    j.status AS job_status,
    ep.company_name,
    su.name AS seeker_name,
    su.email AS seeker_email,
    jsp.skills AS seeker_skills,
    jsp.qualification AS seeker_qualification,
    jsp.preferred_shift AS seeker_preferred_shift
FROM applications a
INNER JOIN jobs j ON a.job_id = j.job_id
INNER JOIN employer_profiles ep ON j.employer_id = ep.employer_id
INNER JOIN job_seeker_profiles jsp ON a.seeker_id = jsp.seeker_id
INNER JOIN users su ON jsp.seeker_id = su.user_id;

-- View 3: Employer summary statistics (COUNT, AVG, SUM, GROUP BY)
CREATE OR REPLACE VIEW vw_employer_job_summary AS
SELECT
    ep.employer_id,
    ep.company_name,
    COUNT(DISTINCT j.job_id) AS total_jobs,
    COUNT(DISTINCT CASE WHEN j.status = 'open' THEN j.job_id END) AS open_jobs,
    ROUND(AVG(j.salary), 2) AS avg_salary,
    COUNT(a.application_id) AS total_applications,
    SUM(CASE WHEN a.application_status = 'pending' THEN 1 ELSE 0 END) AS pending_count,
    SUM(CASE WHEN a.application_status = 'accepted' THEN 1 ELSE 0 END) AS accepted_count,
    SUM(CASE WHEN a.application_status = 'rejected' THEN 1 ELSE 0 END) AS rejected_count
FROM employer_profiles ep
LEFT JOIN jobs j ON ep.employer_id = j.employer_id
LEFT JOIN applications a ON j.job_id = a.job_id
GROUP BY ep.employer_id, ep.company_name;

-- ----------------------------------------------------------------------------
-- 9. TRIGGER (Preserved status-change audit trigger)
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS track_application_status;

DELIMITER $$

CREATE TRIGGER track_application_status
AFTER UPDATE ON applications
FOR EACH ROW
BEGIN
    IF OLD.application_status <> NEW.application_status THEN
        INSERT INTO application_status_history
            (application_id, old_status, new_status)
        VALUES
            (OLD.application_id, OLD.application_status, NEW.application_status);
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- 10. STORED PROCEDURES (Transactional application & status update)
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_apply_for_job$$

CREATE PROCEDURE sp_apply_for_job(
    IN  p_job_id    INT,
    IN  p_seeker_id INT,
    OUT p_result    VARCHAR(30)
)
proc_block: BEGIN
    DECLARE v_job_status VARCHAR(20);
    DECLARE v_seeker_exists INT DEFAULT 0;
    DECLARE v_dup_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR';
    END;

    START TRANSACTION;

    SELECT status INTO v_job_status
    FROM jobs
    WHERE job_id = p_job_id
    LIMIT 1;

    IF v_job_status IS NULL OR v_job_status <> 'open' THEN
        ROLLBACK;
        SET p_result = 'JOB_UNAVAILABLE';
        LEAVE proc_block;
    END IF;

    SELECT COUNT(*) INTO v_seeker_exists
    FROM job_seeker_profiles
    WHERE seeker_id = p_seeker_id;

    IF v_seeker_exists = 0 THEN
        ROLLBACK;
        SET p_result = 'SEEKER_NOT_FOUND';
        LEAVE proc_block;
    END IF;

    SELECT COUNT(*) INTO v_dup_count
    FROM applications
    WHERE job_id = p_job_id AND seeker_id = p_seeker_id;

    IF v_dup_count > 0 THEN
        ROLLBACK;
        SET p_result = 'DUPLICATE';
        LEAVE proc_block;
    END IF;

    INSERT INTO applications (job_id, seeker_id, application_status)
    VALUES (p_job_id, p_seeker_id, 'pending');

    COMMIT;
    SET p_result = 'APPLIED';
END$$

DROP PROCEDURE IF EXISTS sp_update_application_status$$

CREATE PROCEDURE sp_update_application_status(
    IN  p_application_id INT,
    IN  p_employer_id    INT,
    IN  p_new_status     VARCHAR(20),
    OUT p_result         VARCHAR(30)
)
proc_block: BEGIN
    DECLARE v_owner_count INT DEFAULT 0;
    DECLARE v_current_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR';
    END;

    IF p_new_status NOT IN ('accepted', 'rejected') THEN
        SET p_result = 'INVALID_STATUS';
        LEAVE proc_block;
    END IF;

    START TRANSACTION;

    SELECT COUNT(*), MAX(a.application_status)
    INTO v_owner_count, v_current_status
    FROM applications a
    INNER JOIN jobs j ON a.job_id = j.job_id
    WHERE a.application_id = p_application_id
      AND j.employer_id = p_employer_id;

    IF v_owner_count = 0 THEN
        ROLLBACK;
        SET p_result = 'FORBIDDEN';
        LEAVE proc_block;
    END IF;

    IF v_current_status <> 'pending' THEN
        ROLLBACK;
        SET p_result = 'ALREADY_DECIDED';
        LEAVE proc_block;
    END IF;

    -- Fires track_application_status trigger to insert into application_status_history
    UPDATE applications
    SET application_status = p_new_status
    WHERE application_id = p_application_id;

    COMMIT;
    SET p_result = 'UPDATED';
END$$

DELIMITER ;
