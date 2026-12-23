package com.jobshare.dao;

import com.jobshare.model.EmployerStats;
import com.jobshare.model.Job;
import com.jobshare.util.DatabaseConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class JobDAO implements JobDAOInterface {

    // Add a new job
    @Override
    public boolean addJob(Job job) {

        String sql = "INSERT INTO jobs (employer_id, job_title, " +
                "job_description, location, salary, first_shift_start, " +
                "first_shift_end, second_shift_start, second_shift_end) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, job.getEmployerId());
            statement.setString(2, job.getJobTitle());
            statement.setString(3, job.getJobDescription());
            statement.setString(4, job.getLocation());
            statement.setBigDecimal(5, job.getSalary());
            statement.setTime(6, Time.valueOf(job.getFirstShiftStart()));
            statement.setTime(7, Time.valueOf(job.getFirstShiftEnd()));
            statement.setTime(8, Time.valueOf(job.getSecondShiftStart()));
            statement.setTime(9, Time.valueOf(job.getSecondShiftEnd()));

            return statement.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }

    // Get all open jobs via vw_open_jobs_details (JOIN + applicant COUNT)
    @Override
    public List<Job> getAllOpenJobs() {

        List<Job> jobs = new ArrayList<>();

        String sql = "SELECT * FROM vw_open_jobs_details ORDER BY posted_at DESC";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql);
                ResultSet result = statement.executeQuery()) {

            while (result.next()) {
                jobs.add(mapOpenJobViewRow(result));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return jobs;
    }

    // Search open jobs by keyword (title/description/company) and/or location
    @Override
    public List<Job> searchOpenJobs(String keyword, String location) {

        List<Job> jobs = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM vw_open_jobs_details WHERE 1=1");
        List<String> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            String pattern = "%" + keyword.trim() + "%";
            sql.append(" AND (job_title LIKE ? OR job_description LIKE ? OR company_name LIKE ?)");
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
        }

        if (location != null && !location.trim().isEmpty()) {
            sql.append(" AND location LIKE ?");
            params.add("%" + location.trim() + "%");
        }

        sql.append(" ORDER BY posted_at DESC");

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                statement.setString(i + 1, params.get(i));
            }

            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    jobs.add(mapOpenJobViewRow(result));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return jobs;
    }

    // Subquery: open jobs the seeker has NOT applied to yet
    @Override
    public List<Job> getRecommendedUnappliedJobs(int seekerId) {

        List<Job> jobs = new ArrayList<>();

        String sql = "SELECT * FROM vw_open_jobs_details "
                + "WHERE job_id NOT IN (SELECT job_id FROM applications WHERE seeker_id = ?) "
                + "ORDER BY posted_at DESC";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, seekerId);

            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    jobs.add(mapOpenJobViewRow(result));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return jobs;
    }

    // Get jobs posted by a particular employer along with applicant counts
    @Override
    public List<Job> getJobsByEmployer(int employerId) {

        List<Job> jobs = new ArrayList<>();

        String sql = "SELECT j.*, COUNT(a.application_id) AS applicant_count "
                + "FROM jobs j "
                + "LEFT JOIN applications a ON j.job_id = a.job_id "
                + "WHERE j.employer_id = ? "
                + "GROUP BY j.job_id "
                + "ORDER BY j.posted_at DESC";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, employerId);

            try (ResultSet result = statement.executeQuery()) {

                while (result.next()) {
                    Job job = new Job(
                            result.getInt("job_id"),
                            result.getInt("employer_id"),
                            result.getString("job_title"),
                            result.getString("job_description"),
                            result.getString("location"),
                            result.getBigDecimal("salary"),
                            result.getTime("first_shift_start").toLocalTime(),
                            result.getTime("first_shift_end").toLocalTime(),
                            result.getTime("second_shift_start").toLocalTime(),
                            result.getTime("second_shift_end").toLocalTime(),
                            result.getString("status"));
                    job.setApplicantCount(result.getInt("applicant_count"));
                    Timestamp postedAt = result.getTimestamp("posted_at");
                    if (postedAt != null) {
                        job.setPostedAt(postedAt.toLocalDateTime());
                    }
                    jobs.add(job);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return jobs;
    }

    @Override
    public Job getJobById(int jobId) {

        String sql = "SELECT j.*, ep.company_name, COUNT(a.application_id) AS applicant_count "
                + "FROM jobs j "
                + "INNER JOIN employer_profiles ep ON j.employer_id = ep.employer_id "
                + "LEFT JOIN applications a ON j.job_id = a.job_id "
                + "WHERE j.job_id = ? "
                + "GROUP BY j.job_id, ep.company_name";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, jobId);

            try (ResultSet result = statement.executeQuery()) {
                if (result.next()) {
                    Job job = new Job(
                            result.getInt("job_id"),
                            result.getInt("employer_id"),
                            result.getString("job_title"),
                            result.getString("job_description"),
                            result.getString("location"),
                            result.getBigDecimal("salary"),
                            result.getTime("first_shift_start").toLocalTime(),
                            result.getTime("first_shift_end").toLocalTime(),
                            result.getTime("second_shift_start").toLocalTime(),
                            result.getTime("second_shift_end").toLocalTime(),
                            result.getString("status"));
                    job.setCompanyName(result.getString("company_name"));
                    job.setApplicantCount(result.getInt("applicant_count"));
                    Timestamp postedAt = result.getTimestamp("posted_at");
                    if (postedAt != null) {
                        job.setPostedAt(postedAt.toLocalDateTime());
                    }
                    return job;
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }

    // Aggregate statistics from vw_employer_job_summary
    @Override
    public EmployerStats getEmployerStats(int employerId) {

        String sql = "SELECT * FROM vw_employer_job_summary WHERE employer_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, employerId);

            try (ResultSet result = statement.executeQuery()) {
                if (result.next()) {
                    BigDecimal avgSalary = result.getBigDecimal("avg_salary");
                    return new EmployerStats(
                            result.getInt("total_jobs"),
                            result.getInt("open_jobs"),
                            avgSalary != null ? avgSalary : BigDecimal.ZERO,
                            result.getInt("total_applications"),
                            result.getInt("pending_count"),
                            result.getInt("accepted_count"),
                            result.getInt("rejected_count"));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return new EmployerStats(0, 0, BigDecimal.ZERO, 0, 0, 0, 0);
    }

    // Toggle job open/closed status with ownership check
    @Override
    public boolean updateJobStatus(int jobId, int employerId, String status) {

        if (!"open".equals(status) && !"closed".equals(status)) {
            return false;
        }

        String sql = "UPDATE jobs SET status = ? WHERE job_id = ? AND employer_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, status);
            statement.setInt(2, jobId);
            statement.setInt(3, employerId);

            return statement.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }

    private Job mapOpenJobViewRow(ResultSet result) throws SQLException {
        Job job = new Job(
                result.getInt("job_id"),
                result.getInt("employer_id"),
                result.getString("job_title"),
                result.getString("job_description"),
                result.getString("location"),
                result.getBigDecimal("salary"),
                result.getTime("first_shift_start").toLocalTime(),
                result.getTime("first_shift_end").toLocalTime(),
                result.getTime("second_shift_start").toLocalTime(),
                result.getTime("second_shift_end").toLocalTime(),
                result.getString("status"));

        job.setCompanyName(result.getString("company_name"));
        job.setEmployerName(result.getString("employer_name"));
        job.setApplicantCount(result.getInt("applicant_count"));
        Timestamp postedAt = result.getTimestamp("posted_at");
        if (postedAt != null) {
            job.setPostedAt(postedAt.toLocalDateTime());
        }
        return job;
    }
}
