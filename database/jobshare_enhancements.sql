-- ============================================================================
-- JobShare - Safe Non-Destructive Enhancements for Existing jobshare_db
-- ============================================================================
-- Preserves all existing tables, records, and the track_application_status trigger.
-- Adds CHECK constraints, indexes, reporting views, and stored procedures.
-- ============================================================================

USE jobshare_db;

-- 1. CHECK CONSTRAINTS (only add if not already present)
SET @has_chk_email := (
    SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND CONSTRAINT_NAME = 'chk_users_email_format'
);
SET @sql_chk_email := IF(@has_chk_email = 0,
    'ALTER TABLE users ADD CONSTRAINT chk_users_email_format CHECK (email LIKE ''%_@_%._%'')',
    'SELECT ''chk_users_email_format already exists'' AS info');
PREPARE stmt FROM @sql_chk_email; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @has_chk_sal := (
    SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'jobs' AND CONSTRAINT_NAME = 'chk_jobs_salary_positive'
);
SET @sql_chk_sal := IF(@has_chk_sal = 0,
    'ALTER TABLE jobs ADD CONSTRAINT chk_jobs_salary_positive CHECK (salary > 0)',
    'SELECT ''chk_jobs_salary_positive already exists'' AS info');
PREPARE stmt FROM @sql_chk_sal; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @has_chk_s1 := (
    SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'jobs' AND CONSTRAINT_NAME = 'chk_jobs_first_shift_valid'
);
SET @sql_chk_s1 := IF(@has_chk_s1 = 0,
    'ALTER TABLE jobs ADD CONSTRAINT chk_jobs_first_shift_valid CHECK (first_shift_end > first_shift_start)',
    'SELECT ''chk_jobs_first_shift_valid already exists'' AS info');
PREPARE stmt FROM @sql_chk_s1; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @has_chk_s2 := (
    SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'jobs' AND CONSTRAINT_NAME = 'chk_jobs_second_shift_valid'
);
SET @sql_chk_s2 := IF(@has_chk_s2 = 0,
    'ALTER TABLE jobs ADD CONSTRAINT chk_jobs_second_shift_valid CHECK (second_shift_end > second_shift_start)',
    'SELECT ''chk_jobs_second_shift_valid already exists'' AS info');
PREPARE stmt FROM @sql_chk_s2; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2. INDEXES (only add if not already present)
SET @has_idx1 := (
    SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'jobs' AND INDEX_NAME = 'idx_jobs_status_posted'
);
SET @sql_idx1 := IF(@has_idx1 = 0,
    'CREATE INDEX idx_jobs_status_posted ON jobs (status, posted_at DESC)',
    'SELECT ''idx_jobs_status_posted already exists'' AS info');
PREPARE stmt FROM @sql_idx1; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @has_idx2 := (
    SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'jobs' AND INDEX_NAME = 'idx_jobs_location'
);
SET @sql_idx2 := IF(@has_idx2 = 0,
    'CREATE INDEX idx_jobs_location ON jobs (location)',
    'SELECT ''idx_jobs_location already exists'' AS info');
PREPARE stmt FROM @sql_idx2; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @has_idx3 := (
    SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'applications' AND INDEX_NAME = 'idx_applications_seeker_status'
);
SET @sql_idx3 := IF(@has_idx3 = 0,
    'CREATE INDEX idx_applications_seeker_status ON applications (seeker_id, application_status)',
    'SELECT ''idx_applications_seeker_status already exists'' AS info');
PREPARE stmt FROM @sql_idx3; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @has_idx4 := (
    SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'application_status_history' AND INDEX_NAME = 'idx_history_app_changed'
);
SET @sql_idx4 := IF(@has_idx4 = 0,
    'CREATE INDEX idx_history_app_changed ON application_status_history (application_id, changed_at)',
    'SELECT ''idx_history_app_changed already exists'' AS info');
PREPARE stmt FROM @sql_idx4; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 3. VIEWS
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

-- 4. STORED PROCEDURES
DROP PROCEDURE IF EXISTS sp_apply_for_job;

DELIMITER $$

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

    UPDATE applications
    SET application_status = p_new_status
    WHERE application_id = p_application_id;

    COMMIT;
    SET p_result = 'UPDATED';
END$$

DELIMITER ;
