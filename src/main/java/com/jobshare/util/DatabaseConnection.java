
package com.jobshare.util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Central JDBC connection helper for JobShare.
 * Supports Railway/cloud MySQL environment variables (when MYSQLHOST is set)
 * and local development via src/main/resources/db.properties.
 */
public class DatabaseConnection {

    private static String url;
    private static String username;
    private static String password;
    private static String initError;

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            String host = trimToNull(System.getenv("MYSQLHOST"));

            if (host != null) {
                String port = trimToNull(System.getenv("MYSQLPORT"));
                String database = trimToNull(System.getenv("MYSQLDATABASE"));
                username = trimToNull(System.getenv("MYSQLUSER"));
                password = System.getenv("MYSQLPASSWORD");

                if (port == null) {
                    port = "3306";
                }
                if (database == null || username == null || password == null) {
                    throw new IllegalStateException(
                            "MYSQLHOST is set, but one or more required environment variables "
                                    + "(MYSQLDATABASE, MYSQLUSER, MYSQLPASSWORD) are missing.");
                }

                url = "jdbc:mysql://" + host + ":" + port + "/" + database
                        + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
            } else {
                Properties properties = new Properties();

                try (InputStream input = DatabaseConnection.class
                        .getClassLoader()
                        .getResourceAsStream("db.properties")) {

                    if (input == null) {
                        throw new IllegalStateException(
                                "db.properties file not found on classpath and MYSQLHOST is not set. "
                                        + "Create src/main/resources/db.properties from db.properties.example.");
                    }

                    properties.load(input);
                }

                url = trimToNull(properties.getProperty("db.url"));
                username = trimToNull(properties.getProperty("db.username"));
                password = properties.getProperty("db.password");

                if (url == null || username == null || password == null) {
                    throw new IllegalStateException(
                            "db.properties is missing required keys: db.url, db.username, or db.password.");
                }
            }
        } catch (Exception e) {
            initError = e.getMessage();
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        if (initError != null) {
            throw new SQLException("Database configuration error: " + initError);
        }
        return DriverManager.getConnection(url, username, password);
    }

    private static String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
