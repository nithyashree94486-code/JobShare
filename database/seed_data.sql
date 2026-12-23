-- ============================================================================
-- JobShare - Idempotent Initial Seed Data (MySQL 8.0)
-- ============================================================================
-- Safe to run multiple times without creating duplicate records or modifying
-- existing users, jobs, or applications.
--
-- Passwords are pre-hashed using com.jobshare.util.PasswordUtil
-- (PBKDF2WithHmacSHA256, 600,000 iterations, 16-byte random salt).
-- Plaintext credentials for presentation are documented in SEED_ACCOUNTS.md.
-- ============================================================================

USE jobshare_db;

START TRANSACTION;

-- ----------------------------------------------------------------------------
-- 1. EMPLOYER USERS (3 realistic fictional employers)
-- ----------------------------------------------------------------------------
INSERT IGNORE INTO users (name, email, password, role)
VALUES
    ('Ananya Deshmukh', 'ananya.deshmukh@cloudbridge.in',
     '600000:JfJsDOefUYU7NNipdu6cag==:uDqYaaRHDpxU5x56LGb8c7YH/bDoQ1GjlhtYL0Rb7mw=', 'employer'),
    ('Vikram Nair', 'vikram.nair@metrohealth.in',
     '600000:KW4DnkSiF9plIHqJpE11eQ==:cUYzV+cLf31Pb3sJ6QRLPTWC+cSjTKLPa3YsPM7rxmE=', 'employer'),
    ('Meera Kulkarni', 'meera.kulkarni@greenleafretail.in',
     '600000:fI6DVI8IxUC56KcsfXpZpQ==:8dIDbq1NIELYheBTERVaHK7DngrrvYd9Gr3JTGFQJWM=', 'employer');

-- Employer profiles (resolved dynamically by email)
INSERT IGNORE INTO employer_profiles (employer_id, company_name, company_description, contact_number)
SELECT u.user_id,
       'CloudBridge Systems',
       'Mid-size IT services firm building cloud-native web apps, customer portals, and automated QA pipelines for growing businesses.',
       '9845011223'
FROM users u
WHERE u.email = 'ananya.deshmukh@cloudbridge.in';

INSERT IGNORE INTO employer_profiles (employer_id, company_name, company_description, contact_number)
SELECT u.user_id,
       'MetroHealth Clinics',
       'Multi-specialty outpatient clinic network offering patient care, diagnostics, and digital appointment support across South India.',
       '9900122334'
FROM users u
WHERE u.email = 'vikram.nair@metrohealth.in';

INSERT IGNORE INTO employer_profiles (employer_id, company_name, company_description, contact_number)
SELECT u.user_id,
       'GreenLeaf Retail',
       'Modern neighborhood grocery and home-essentials chain focused on fast billing, inventory accuracy, and friendly in-store service.',
       '9740033445'
FROM users u
WHERE u.email = 'meera.kulkarni@greenleafretail.in';

-- ----------------------------------------------------------------------------
-- 2. JOB SEEKER USERS (3 realistic fictional job seekers)
-- ----------------------------------------------------------------------------
INSERT IGNORE INTO users (name, email, password, role)
VALUES
    ('Rohan Verma', 'rohan.verma@jobmail.in',
     '600000:m0zDYlSZB8LzkTFIubRBaQ==:hDGBx4peu4uIQV4zrkHlXd5zumJvCFS2bnxUMDnrewk=', 'seeker'),
    ('Divya Menon', 'divya.menon@jobmail.in',
     '600000:KzaLDYYiFWx8kwPmHaDYGw==:pWAAkAovMC8ZZwr49Qmc0tXKaQbg/TUAMIuQcbTE3P8=', 'seeker'),
    ('Aditya Joshi', 'aditya.joshi@jobmail.in',
     '600000:5YaMSLpgY4SgWcaFj6C7UA==:5RJh0Z8+EKK73zMw+qtSsvU0YxEtVTvT7sHQjH+85i4=', 'seeker');

-- Job seeker profiles
INSERT IGNORE INTO job_seeker_profiles (seeker_id, skills, qualification, preferred_shift)
SELECT u.user_id,
       'Java, SQL, HTML, CSS, Spring Boot, Git',
       'B.E. Computer Science',
       'first'
FROM users u
WHERE u.email = 'rohan.verma@jobmail.in';

INSERT IGNORE INTO job_seeker_profiles (seeker_id, skills, qualification, preferred_shift)
SELECT u.user_id,
       'MS Excel, Billing Software, Communication, Customer Support, Data Entry',
       'B.Com (Computers)',
       'second'
FROM users u
WHERE u.email = 'divya.menon@jobmail.in';

INSERT IGNORE INTO job_seeker_profiles (seeker_id, skills, qualification, preferred_shift)
SELECT u.user_id,
       'Python, MySQL, Manual Testing, Documentation, Problem Solving',
       'BCA',
       'either'
FROM users u
WHERE u.email = 'aditya.joshi@jobmail.in';

-- ----------------------------------------------------------------------------
-- 3. JOB POSTINGS (6 realistic two-shift jobs, 2 per employer)
-- ----------------------------------------------------------------------------
INSERT INTO jobs (employer_id, job_title, job_description, location, salary,
                  first_shift_start, first_shift_end, second_shift_start, second_shift_end, status)
SELECT u.user_id,
       'Junior Java Support Engineer',
       'Assist enterprise clients with application monitoring, SQL query checks, and bug reproduction on Java web portals. Ideal for graduates with Java, JDBC, and basic Linux familiarity.',
       'Bengaluru', 22000.00, '09:00:00', '13:00:00', '14:00:00', '18:00:00', 'open'
FROM users u
WHERE u.email = 'ananya.deshmukh@cloudbridge.in'
  AND NOT EXISTS (
      SELECT 1 FROM jobs j WHERE j.employer_id = u.user_id AND j.job_title = 'Junior Java Support Engineer'
  );

INSERT INTO jobs (employer_id, job_title, job_description, location, salary,
                  first_shift_start, first_shift_end, second_shift_start, second_shift_end, status)
SELECT u.user_id,
       'Web Content & QA Associate',
       'Verify responsive web pages, execute manual regression checklists, and update product documentation using HTML/CSS. Strong attention to detail required.',
       'Hyderabad', 17500.00, '08:30:00', '12:30:00', '13:30:00', '17:30:00', 'open'
FROM users u
WHERE u.email = 'ananya.deshmukh@cloudbridge.in'
  AND NOT EXISTS (
      SELECT 1 FROM jobs j WHERE j.employer_id = u.user_id AND j.job_title = 'Web Content & QA Associate'
  );

INSERT INTO jobs (employer_id, job_title, job_description, location, salary,
                  first_shift_start, first_shift_end, second_shift_start, second_shift_end, status)
SELECT u.user_id,
       'Front Desk Patient Coordinator',
       'Manage outpatient check-ins, appointment scheduling, and patient inquiries across morning or evening clinic shifts. Good spoken communication and basic computer skills required.',
       'Bengaluru', 14000.00, '08:00:00', '12:00:00', '16:00:00', '20:00:00', 'open'
FROM users u
WHERE u.email = 'vikram.nair@metrohealth.in'
  AND NOT EXISTS (
      SELECT 1 FROM jobs j WHERE j.employer_id = u.user_id AND j.job_title = 'Front Desk Patient Coordinator'
  );

INSERT INTO jobs (employer_id, job_title, job_description, location, salary,
                  first_shift_start, first_shift_end, second_shift_start, second_shift_end, status)
SELECT u.user_id,
       'Medical Records Data Operator',
       'Digitize lab reports, maintain patient record accuracy in internal databases, and prepare daily summary sheets. Proficiency in MS Excel and data entry accuracy preferred.',
       'Mysuru', 13500.00, '09:00:00', '13:00:00', '14:00:00', '18:00:00', 'open'
FROM users u
WHERE u.email = 'vikram.nair@metrohealth.in'
  AND NOT EXISTS (
      SELECT 1 FROM jobs j WHERE j.employer_id = u.user_id AND j.job_title = 'Medical Records Data Operator'
  );

INSERT INTO jobs (employer_id, job_title, job_description, location, salary,
                  first_shift_start, first_shift_end, second_shift_start, second_shift_end, status)
SELECT u.user_id,
       'Store Operations Associate',
       'Coordinate shelf restocking, assist customers with product queries, and handle store opening or closing checklists in a fast-paced retail environment.',
       'Pune', 12500.00, '07:30:00', '11:30:00', '16:30:00', '20:30:00', 'open'
FROM users u
WHERE u.email = 'meera.kulkarni@greenleafretail.in'
  AND NOT EXISTS (
      SELECT 1 FROM jobs j WHERE j.employer_id = u.user_id AND j.job_title = 'Store Operations Associate'
  );

INSERT INTO jobs (employer_id, job_title, job_description, location, salary,
                  first_shift_start, first_shift_end, second_shift_start, second_shift_end, status)
SELECT u.user_id,
       'Inventory & Billing Executive',
       'Operate point-of-sale billing counters, reconcile daily cash/UPI totals, and track low-stock alerts using inventory software.',
       'Bengaluru', 14500.00, '09:30:00', '13:30:00', '14:30:00', '18:30:00', 'open'
FROM users u
WHERE u.email = 'meera.kulkarni@greenleafretail.in'
  AND NOT EXISTS (
      SELECT 1 FROM jobs j WHERE j.employer_id = u.user_id AND j.job_title = 'Inventory & Billing Executive'
  );

-- ----------------------------------------------------------------------------
-- 4. APPLICATIONS (5 realistic applications across jobs & seekers)
--    Inserted as 'pending' first so subsequent UPDATEs fire the
--    track_application_status trigger and populate application_status_history.
-- ----------------------------------------------------------------------------
INSERT IGNORE INTO applications (job_id, seeker_id, application_status)
SELECT j.job_id, s.user_id, 'pending'
FROM jobs j
INNER JOIN users e ON j.employer_id = e.user_id
CROSS JOIN users s
WHERE e.email = 'ananya.deshmukh@cloudbridge.in'
  AND j.job_title = 'Junior Java Support Engineer'
  AND s.email = 'rohan.verma@jobmail.in';

INSERT IGNORE INTO applications (job_id, seeker_id, application_status)
SELECT j.job_id, s.user_id, 'pending'
FROM jobs j
INNER JOIN users e ON j.employer_id = e.user_id
CROSS JOIN users s
WHERE e.email = 'ananya.deshmukh@cloudbridge.in'
  AND j.job_title = 'Web Content & QA Associate'
  AND s.email = 'rohan.verma@jobmail.in';

INSERT IGNORE INTO applications (job_id, seeker_id, application_status)
SELECT j.job_id, s.user_id, 'pending'
FROM jobs j
INNER JOIN users e ON j.employer_id = e.user_id
CROSS JOIN users s
WHERE e.email = 'vikram.nair@metrohealth.in'
  AND j.job_title = 'Front Desk Patient Coordinator'
  AND s.email = 'divya.menon@jobmail.in';

INSERT IGNORE INTO applications (job_id, seeker_id, application_status)
SELECT j.job_id, s.user_id, 'pending'
FROM jobs j
INNER JOIN users e ON j.employer_id = e.user_id
CROSS JOIN users s
WHERE e.email = 'meera.kulkarni@greenleafretail.in'
  AND j.job_title = 'Inventory & Billing Executive'
  AND s.email = 'divya.menon@jobmail.in';

INSERT IGNORE INTO applications (job_id, seeker_id, application_status)
SELECT j.job_id, s.user_id, 'pending'
FROM jobs j
INNER JOIN users e ON j.employer_id = e.user_id
CROSS JOIN users s
WHERE e.email = 'vikram.nair@metrohealth.in'
  AND j.job_title = 'Medical Records Data Operator'
  AND s.email = 'aditya.joshi@jobmail.in';

-- Trigger-audited status transitions (only run if still pending)
UPDATE applications a
INNER JOIN jobs j ON a.job_id = j.job_id
INNER JOIN users e ON j.employer_id = e.user_id
INNER JOIN users s ON a.seeker_id = s.user_id
SET a.application_status = 'accepted'
WHERE e.email = 'ananya.deshmukh@cloudbridge.in'
  AND j.job_title = 'Junior Java Support Engineer'
  AND s.email = 'rohan.verma@jobmail.in'
  AND a.application_status = 'pending';

UPDATE applications a
INNER JOIN jobs j ON a.job_id = j.job_id
INNER JOIN users e ON j.employer_id = e.user_id
INNER JOIN users s ON a.seeker_id = s.user_id
SET a.application_status = 'accepted'
WHERE e.email = 'vikram.nair@metrohealth.in'
  AND j.job_title = 'Front Desk Patient Coordinator'
  AND s.email = 'divya.menon@jobmail.in'
  AND a.application_status = 'pending';

UPDATE applications a
INNER JOIN jobs j ON a.job_id = j.job_id
INNER JOIN users e ON j.employer_id = e.user_id
INNER JOIN users s ON a.seeker_id = s.user_id
SET a.application_status = 'rejected'
WHERE e.email = 'meera.kulkarni@greenleafretail.in'
  AND j.job_title = 'Inventory & Billing Executive'
  AND s.email = 'divya.menon@jobmail.in'
  AND a.application_status = 'pending';

COMMIT;
