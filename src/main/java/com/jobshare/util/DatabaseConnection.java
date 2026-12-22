
package com.jobshare.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.io.InputStream;
import java.util.Properties;

public class DatabaseConnection {

    private static String url;
    private static String username;
    private static String password;

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            // First check Railway environment variables
            String host = System.getenv("MYSQLHOST");

            if (host != null && !host.isEmpty()) {

                String port = System.getenv("MYSQLPORT");
                String database = System.getenv("MYSQL_DATABASE");

                username = System.getenv("MYSQLUSER");
                password = System.getenv("MYSQLPASSWORD");

                url = "jdbc:mysql://" + host + ":" + port + "/" + database
                        + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

            } else {

                // Otherwise use local db.properties
                Properties properties = new Properties();

                try (InputStream input = DatabaseConnection.class
                        .getClassLoader()
                        .getResourceAsStream("db.properties")) {

                    if (input == null) {
                        throw new RuntimeException("db.properties file not found");
                    }

                    properties.load(input);
                }

                url = properties.getProperty("db.url");
                username = properties.getProperty("db.username");
                password = properties.getProperty("db.password");
            }

        } catch (Exception e) {
            throw new RuntimeException(
                    "Failed to load database configuration", e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, username, password);
    }
}
