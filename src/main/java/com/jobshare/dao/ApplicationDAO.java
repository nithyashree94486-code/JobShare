
package com.jobshare.dao;

import com.jobshare.model.Application;
import com.jobshare.util.DatabaseConnection;
import com.jobshare.exception.DuplicateApplicationException;
import com.jobshare.exception.DatabaseOperationException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class ApplicationDAO implements ApplicationDAOInterface {

    // Apply for a job
    @Override
    public boolean applyForJob(int jobId, int seekerId)
            throws DuplicateApplicationException, DatabaseOperationException {

        String sql = "insert into applications (job_id, seeker_id) values (?, ?)";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, jobId);
            statement.setInt(2, seekerId);

            return statement.executeUpdate() > 0;

        } catch (SQLIntegrityConstraintViolationException e) {

            throw new DuplicateApplicationException(
                    "You have already applied for this job.");

        } catch (SQLException e) {

            if ("23000".equals(e.getSQLState()) && e.getErrorCode() == 1062) {
                throw new DuplicateApplicationException(
                        "You have already applied for this job.");
            }

            throw new DatabaseOperationException(
                    "Unable to submit job application.", e);
        }
    }

    // Get all applications for a particular job
    @Override
    public List<Application> getApplicationsByJob(int jobId) {

        List<Application> applications = new ArrayList<>();

        String sql = "select * from applications where job_id = ? order by applied_at desc";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, jobId);

            try (ResultSet result = statement.executeQuery()) {

                while (result.next()) {

                    Timestamp timestamp = result.getTimestamp("applied_at");

                    Application application = new Application(
                            result.getInt("application_id"),
                            result.getInt("job_id"),
                            result.getInt("seeker_id"),
                            result.getString("application_status"),
                            timestamp.toLocalDateTime());

                    applications.add(application);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return applications;
    }

    // Update application status
    @Override
    public boolean updateApplicationStatus(int applicationId, String status) {

        String sql = "update applications set application_status = ? " +
                "where application_id = ?";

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
}
