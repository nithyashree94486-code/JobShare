
package com.jobshare.dao;

import com.jobshare.model.User;
import com.jobshare.model.Employer;
import com.jobshare.model.JobSeeker;
import com.jobshare.util.DatabaseConnection;
import com.jobshare.util.PasswordUtil;
import com.jobshare.exception.InvalidLoginException;
import com.jobshare.exception.DatabaseOperationException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class UserDAO implements UserDAOInterface {

    @Override
    public User login(String email, String password)
            throws InvalidLoginException, DatabaseOperationException {

        if (email == null || email.trim().isEmpty() || password == null || password.isEmpty()) {
            throw new InvalidLoginException("Email and password are required.");
        }

        String normalizedEmail = email.trim().toLowerCase();

        String sql = "SELECT u.user_id, u.name, u.email, u.password, u.role, "
                + "e.company_name, e.company_description, e.contact_number, "
                + "s.skills, s.qualification, s.preferred_shift "
                + "FROM users u "
                + "LEFT JOIN employer_profiles e ON u.user_id = e.employer_id "
                + "LEFT JOIN job_seeker_profiles s ON u.user_id = s.seeker_id "
                + "WHERE LOWER(u.email) = ?";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, normalizedEmail);

            try (ResultSet result = statement.executeQuery()) {

                if (result.next()) {

                    int userId = result.getInt("user_id");
                    String name = result.getString("name");
                    String userEmail = result.getString("email");
                    String storedPassword = result.getString("password");
                    String role = result.getString("role");

                    boolean passwordMatches = storedPassword != null
                            && PasswordUtil.verifyPassword(password, storedPassword);

                    if (!passwordMatches) {
                        throw new InvalidLoginException(
                                "Invalid email or password.");
                    }

                    if ("employer".equals(role)) {
                        String companyName = result.getString("company_name");
                        if (companyName == null) {
                            throw new DatabaseOperationException("Employer profile not found.");
                        }
                        return new Employer(
                                userId,
                                name,
                                userEmail,
                                storedPassword,
                                companyName,
                                result.getString("company_description"),
                                result.getString("contact_number"));
                    } else if ("seeker".equals(role)) {
                        String preferredShift = result.getString("preferred_shift");
                        if (preferredShift == null) {
                            throw new DatabaseOperationException("Job seeker profile not found.");
                        }
                        return new JobSeeker(
                                userId,
                                name,
                                userEmail,
                                storedPassword,
                                result.getString("skills"),
                                result.getString("qualification"),
                                preferredShift);
                    }

                    throw new DatabaseOperationException("Unknown user role: " + role);
                }
            }

        } catch (SQLException e) {
            throw new DatabaseOperationException(
                    "Database error during login.", e);
        }

        throw new InvalidLoginException("Invalid email or password.");
    }
}
