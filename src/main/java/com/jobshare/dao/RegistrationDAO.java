
package com.jobshare.dao;

import com.jobshare.model.Employer;
import com.jobshare.model.JobSeeker;
import com.jobshare.util.DatabaseConnection;
import com.jobshare.util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

public class RegistrationDAO implements RegistrationDAOInterface {

    @Override
    public boolean emailExists(String email) {
        if (email == null || email.trim().isEmpty()) {
            return false;
        }
        String sql = "SELECT 1 FROM users WHERE LOWER(email) = ? LIMIT 1";
        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, email.trim().toLowerCase());
            try (ResultSet result = statement.executeQuery()) {
                return result.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Register a new employer
    public boolean registerEmployer(Employer employer) {

        String userSql = "insert into users (name, email, password, role) "
                + "values (?, ?, ?, 'employer')";

        String profileSql = "insert into employer_profiles "
                + "(employer_id, company_name, company_description, contact_number) "
                + "values (?, ?, ?, ?)";

        try (Connection connection = DatabaseConnection.getConnection()) {

            connection.setAutoCommit(false);

            try {
                int userId;

                String hashedPassword = PasswordUtil.hashPassword(employer.getPassword());

                try (PreparedStatement userStatement = connection.prepareStatement(
                        userSql, Statement.RETURN_GENERATED_KEYS)) {

                    userStatement.setString(1, employer.getName());
                    userStatement.setString(2, employer.getEmail());
                    userStatement.setString(3, hashedPassword);

                    userStatement.executeUpdate();

                    try (ResultSet keys = userStatement.getGeneratedKeys()) {
                        if (!keys.next()) {
                            connection.rollback();
                            return false;
                        }

                        userId = keys.getInt(1);
                    }
                }

                try (PreparedStatement profileStatement = connection.prepareStatement(profileSql)) {

                    profileStatement.setInt(1, userId);
                    profileStatement.setString(2, employer.getCompanyName());
                    profileStatement.setString(3, employer.getCompanyDescription());
                    profileStatement.setString(4, employer.getContactNumber());

                    profileStatement.executeUpdate();
                }

                connection.commit();
                return true;

            } catch (Exception e) {
                connection.rollback();
                e.printStackTrace();
                return false;
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Register a new job seeker
    public boolean registerJobSeeker(JobSeeker seeker) {

        String userSql = "insert into users (name, email, password, role) "
                + "values (?, ?, ?, 'seeker')";

        String profileSql = "insert into job_seeker_profiles "
                + "(seeker_id, skills, qualification, preferred_shift) "
                + "values (?, ?, ?, ?)";

        try (Connection connection = DatabaseConnection.getConnection()) {

            connection.setAutoCommit(false);

            try {
                int userId;

                String hashedPassword = PasswordUtil.hashPassword(seeker.getPassword());

                try (PreparedStatement userStatement = connection.prepareStatement(
                        userSql, Statement.RETURN_GENERATED_KEYS)) {

                    userStatement.setString(1, seeker.getName());
                    userStatement.setString(2, seeker.getEmail());
                    userStatement.setString(3, hashedPassword);

                    userStatement.executeUpdate();

                    try (ResultSet keys = userStatement.getGeneratedKeys()) {
                        if (!keys.next()) {
                            connection.rollback();
                            return false;
                        }

                        userId = keys.getInt(1);
                    }
                }

                try (PreparedStatement profileStatement = connection.prepareStatement(profileSql)) {

                    profileStatement.setInt(1, userId);
                    profileStatement.setString(2, seeker.getSkills());
                    profileStatement.setString(3, seeker.getQualification());
                    profileStatement.setString(4, seeker.getPreferredShift());

                    profileStatement.executeUpdate();
                }

                connection.commit();
                return true;

            } catch (Exception e) {
                connection.rollback();
                e.printStackTrace();
                return false;
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
