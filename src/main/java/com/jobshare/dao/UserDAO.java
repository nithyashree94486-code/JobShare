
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

        String sql = "select * from users where email = ?";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, email);

            try (ResultSet result = statement.executeQuery()) {

                if (result.next()) {

                    int userId = result.getInt("user_id");
                    String name = result.getString("name");
                    String userEmail = result.getString("email");
                    String storedPassword = result.getString("password");
                    String role = result.getString("role");

                    // Verify the entered password
                    boolean passwordMatches = PasswordUtil.verifyPassword(
                            password, storedPassword);

                    System.out.println("LOGIN DEBUG - Email found: " + userEmail);
                    System.out.println("LOGIN DEBUG - Password hash format: "
                            + storedPassword.startsWith("600000:"));
                    System.out.println("LOGIN DEBUG - Password matches: "
                            + passwordMatches);

                    if (!passwordMatches) {
                        throw new InvalidLoginException(
                                "Invalid email or password.");
                    }

                    // Load employer profile
                    if (role.equals("employer")) {

                        String profileSql = "select * from employer_profiles where employer_id = ?";

                        try (PreparedStatement profileStatement = connection.prepareStatement(profileSql)) {

                            profileStatement.setInt(1, userId);

                            try (ResultSet profileResult = profileStatement.executeQuery()) {

                                if (profileResult.next()) {

                                    return new Employer(
                                            userId,
                                            name,
                                            userEmail,
                                            storedPassword,
                                            profileResult.getString("company_name"),
                                            profileResult.getString("company_description"),
                                            profileResult.getString("contact_number"));
                                }
                            }
                        }

                    } else if (role.equals("seeker")) {

                        String profileSql = "select * from job_seeker_profiles where seeker_id = ?";

                        try (PreparedStatement profileStatement = connection.prepareStatement(profileSql)) {

                            profileStatement.setInt(1, userId);

                            try (ResultSet profileResult = profileStatement.executeQuery()) {

                                if (profileResult.next()) {

                                    return new JobSeeker(
                                            userId,
                                            name,
                                            userEmail,
                                            storedPassword,
                                            profileResult.getString("skills"),
                                            profileResult.getString("qualification"),
                                            profileResult.getString("preferred_shift"));
                                }
                            }
                        }
                    }

                    throw new DatabaseOperationException(
                            "User profile not found.");
                }
            }

        } catch (SQLException e) {

            throw new DatabaseOperationException(
                    "Database error during login.", e);
        }

        throw new InvalidLoginException(
                "Invalid email or password.");
    }
}
