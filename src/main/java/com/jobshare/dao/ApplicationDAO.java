
package com.jobshare.dao;

import com.jobshare.model.Application;
import com.jobshare.model.ApplicationStatusHistory;
import com.jobshare.util.DatabaseConnection;
import com.jobshare.exception.DuplicateApplicationException;
import com.jobshare.exception.DatabaseOperationException;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ApplicationDAO implements ApplicationDAOInterface {

    // Apply for a job using transactional stored procedure sp_apply_for_job
    @Override
    public boolean applyForJob(int jobId, int seekerId)
            throws DuplicateApplicationException, DatabaseOperationException {

        String callSql = "{CALL sp_apply_for_job(?, ?, ?)}";

        try (Connection connection = DatabaseConnection.getConnection();
                CallableStatement statement = connection.prepareCall(callSql)) {

            statement.setInt(1, jobId);
            statement.setInt(2, seekerId);
            statement.registerOutParameter(3, Types.VARCHAR);

            statement.execute();
            String result = statement.getString(3);

            if ("APPLIED".equals(result)) {
                return true;
            }
            if ("DUPLICATE".equals(result)) {
                throw new DuplicateApplicationException(
                        "You have already applied for this job.");
            }
            if ("JOB_UNAVAILABLE".equals(result)) {
                throw new DatabaseOperationException(
                        "This job is no longer open for applications.");
            }
            throw new DatabaseOperationException(
                    "Unable to submit job application (code: " + result + ").");

        } catch (SQLException e) {
            if ("23000".equals(e.getSQLState()) && e.getErrorCode() == 1062) {
                throw new DuplicateApplicationException(
                        "You have already applied for this job.");
            }
            throw new DatabaseOperationException(
                    "Unable to submit job application.", e);
        }
    }

    // Get all applications for a job (with seeker profile details from
    // vw_application_details)
    @Override
    public List<Application> getApplicationsByJob(int jobId) {

        List<Application> applications = new ArrayList<>();

        String sql = "SELECT * FROM vw_application_details WHERE job_id = ? ORDER BY applied_at DESC";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, jobId);

            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    applications.add(mapApplicationViewRow(result));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return applications;
    }

    // Get all applications submitted by a job seeker (with job & company details)
    @Override
    public List<Application> getApplicationsBySeeker(int seekerId) {

        List<Application> applications = new ArrayList<>();

        String sql = "SELECT * FROM vw_application_details WHERE seeker_id = ? ORDER BY applied_at DESC";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, seekerId);

            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    applications.add(mapApplicationViewRow(result));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return applications;
    }

    // Map job_id -> application_status for quick status badges on job listings
    @Override
    public Map<Integer, String> getAppliedStatusMapBySeeker(int seekerId) {

        Map<Integer, String> statusMap = new HashMap<>();

        String sql = "SELECT job_id, application_status FROM applications WHERE seeker_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, seekerId);

            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    statusMap.put(
                            result.getInt("job_id"),
                            result.getString("application_status"));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return statusMap;
    }

    // Update application status (legacy 2-arg signature)
    @Override
    public boolean updateApplicationStatus(int applicationId, String status) {

        String sql = "UPDATE applications SET application_status = ? WHERE application_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, status);
            statement.setInt(2, applicationId);

            return statement.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }

    // Update application status using transactional stored procedure with ownership
    // check
    @Override
    public boolean updateApplicationStatus(int applicationId, int employerId, String status) {

        String callSql = "{CALL sp_update_application_status(?, ?, ?, ?)}";

        try (Connection connection = DatabaseConnection.getConnection();
                CallableStatement statement = connection.prepareCall(callSql)) {

            statement.setInt(1, applicationId);
            statement.setInt(2, employerId);
            statement.setString(3, status);
            statement.registerOutParameter(4, Types.VARCHAR);

            statement.execute();
            return "UPDATED".equals(statement.getString(4));

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }

    // Fetch trigger-populated audit history for a job (JOIN across history,
    // applications, jobs, users)
    @Override
    public List<ApplicationStatusHistory> getHistoryByJob(int jobId) {

        List<ApplicationStatusHistory> historyList = new ArrayList<>();

        String sql = "SELECT h.history_id, h.application_id, j.job_title, u.name AS seeker_name, "
                + "h.old_status, h.new_status, h.changed_at "
                + "FROM application_status_history h "
                + "INNER JOIN applications a ON h.application_id = a.application_id "
                + "INNER JOIN jobs j ON a.job_id = j.job_id "
                + "INNER JOIN users u ON a.seeker_id = u.user_id "
                + "WHERE a.job_id = ? "
                + "ORDER BY h.changed_at DESC, h.history_id DESC";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, jobId);

            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    Timestamp changedAt = result.getTimestamp("changed_at");
                    historyList.add(new ApplicationStatusHistory(
                            result.getInt("history_id"),
                            result.getInt("application_id"),
                            result.getString("job_title"),
                            result.getString("seeker_name"),
                            result.getString("old_status"),
                            result.getString("new_status"),
                            changedAt != null ? changedAt.toLocalDateTime() : null));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return historyList;
    }

    // Fetch trigger-populated audit history for a seeker
    @Override
    public List<ApplicationStatusHistory> getHistoryBySeeker(int seekerId) {

        List<ApplicationStatusHistory> historyList = new ArrayList<>();

        String sql = "SELECT h.history_id, h.application_id, j.job_title, u.name AS seeker_name, "
                + "h.old_status, h.new_status, h.changed_at "
                + "FROM application_status_history h "
                + "INNER JOIN applications a ON h.application_id = a.application_id "
                + "INNER JOIN jobs j ON a.job_id = j.job_id "
                + "INNER JOIN users u ON a.seeker_id = u.user_id "
                + "WHERE a.seeker_id = ? "
                + "ORDER BY h.changed_at DESC, h.history_id DESC";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, seekerId);

            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    Timestamp changedAt = result.getTimestamp("changed_at");
                    historyList.add(new ApplicationStatusHistory(
                            result.getInt("history_id"),
                            result.getInt("application_id"),
                            result.getString("job_title"),
                            result.getString("seeker_name"),
                            result.getString("old_status"),
                            result.getString("new_status"),
                            changedAt != null ? changedAt.toLocalDateTime() : null));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return historyList;
    }

    // Aggregate status counts for job seeker dashboard
    @Override
    public Map<String, Integer> getSeekerApplicationSummary(int seekerId) {

        Map<String, Integer> stats = new HashMap<>();
        stats.put("total", 0);
        stats.put("pending", 0);
        stats.put("accepted", 0);
        stats.put("rejected", 0);

        String sql = "SELECT COUNT(*) AS total, "
                + "COALESCE(SUM(CASE WHEN application_status = 'pending' THEN 1 ELSE 0 END), 0) AS pending_cnt, "
                + "COALESCE(SUM(CASE WHEN application_status = 'accepted' THEN 1 ELSE 0 END), 0) AS accepted_cnt, "
                + "COALESCE(SUM(CASE WHEN application_status = 'rejected' THEN 1 ELSE 0 END), 0) AS rejected_cnt "
                + "FROM applications WHERE seeker_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, seekerId);

            try (ResultSet result = statement.executeQuery()) {
                if (result.next()) {
                    stats.put("total", result.getInt("total"));
                    stats.put("pending", result.getInt("pending_cnt"));
                    stats.put("accepted", result.getInt("accepted_cnt"));
                    stats.put("rejected", result.getInt("rejected_cnt"));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return stats;
    }

    private Application mapApplicationViewRow(ResultSet result) throws SQLException {
        Timestamp timestamp = result.getTimestamp("applied_at");

        Application application = new Application(
                result.getInt("application_id"),
                result.getInt("job_id"),
                result.getInt("seeker_id"),
                result.getString("application_status"),
                timestamp != null ? timestamp.toLocalDateTime() : null);

        application.setJobTitle(result.getString("job_title"));
        application.setCompanyName(result.getString("company_name"));
        application.setLocation(result.getString("location"));
        application.setSalary(result.getBigDecimal("salary"));
        application.setSeekerName(result.getString("seeker_name"));
        application.setSeekerEmail(result.getString("seeker_email"));
        application.setSeekerSkills(result.getString("seeker_skills"));
        application.setSeekerQualification(result.getString("seeker_qualification"));
        application.setSeekerPreferredShift(result.getString("seeker_preferred_shift"));

        return application;
    }
}
