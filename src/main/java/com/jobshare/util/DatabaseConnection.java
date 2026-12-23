package com.jobshare.util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Central JDBC connection helper for JobShare.
 * Supports Railway/cloud MySQL environment variables and local db.properties.
 * Never prints or exposes database passwords.
 */
public class DatabaseConnection {

    private static String url;
    private static String username;
    private static String password;
    private static String initError;
    private static String configMode = "uninitialized";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            String host = firstEnv("MYSQLHOST", "MYSQL_HOST");
            String railwayUrl = firstEnv("MYSQL_URL", "DATABASE_URL");
            String railwayEnv = trimToNull(System.getenv("RAILWAY_ENVIRONMENT"));

            if (host != null) {
                configMode = "env-vars";
                String port = firstEnv("MYSQLPORT", "MYSQL_PORT");
                String database = firstEnv("MYSQLDATABASE", "MYSQL_DATABASE");
                username = firstEnv("MYSQLUSER", "MYSQL_USER");
                password = firstEnvRaw("MYSQLPASSWORD", "MYSQL_PASSWORD");

                if (port == null) {
                    port = "3306";
                }
                if (database == null || username == null || password == null) {
                    throw new IllegalStateException(
                            "MYSQLHOST is set, but missing required variables: "
                                    + (database == null ? "MYSQLDATABASE " : "")
                                    + (username == null ? "MYSQLUSER " : "")
                                    + (password == null ? "MYSQLPASSWORD " : ""));
                }

                url = "jdbc:mysql://" + host + ":" + port + "/" + database
                        + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&connectTimeout=10000&socketTimeout=30000";
                System.out.println("[JobShare DB] Configured via env vars -> host=" + host + ", port=" + port + ", db=" + database + ", user=" + username);
            } else if (railwayUrl != null && railwayUrl.startsWith("mysql://")) {
                configMode = "env-mysql-url";
                // Parse mysql://user:pass@host:port/database
                java.net.URI uri = java.net.URI.create(railwayUrl);
                String parsedHost = uri.getHost();
                int parsedPort = uri.getPort() > 0 ? uri.getPort() : 3306;
                String path = uri.getPath();
                String parsedDb = (path != null && path.startsWith("/")) ? path.substring(1) : path;
                String userInfo = uri.getUserInfo();
                if (userInfo != null && userInfo.contains(":")) {
                    int idx = userInfo.indexOf(':');
                    username = userInfo.substring(0, idx);
                    password = userInfo.substring(idx + 1);
                }
                if (parsedHost == null || parsedDb == null || parsedDb.isEmpty() || username == null || password == null) {
                    throw new IllegalStateException("MYSQL_URL is set but could not be parsed completely.");
                }
                url = "jdbc:mysql://" + parsedHost + ":" + parsedPort + "/" + parsedDb
                        + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&connectTimeout=10000&socketTimeout=30000";
                System.out.println("[JobShare DB] Configured via MYSQL_URL -> host=" + parsedHost + ", port=" + parsedPort + ", db=" + parsedDb + ", user=" + username);
            } else if (railwayEnv != null) {
                configMode = "railway-missing-vars";
                throw new IllegalStateException(
                        "Running in Railway environment '" + railwayEnv + "', but MySQL variables are missing or empty. "
                                + "Add MYSQLHOST, MYSQLPORT, MYSQLDATABASE, MYSQLUSER, and MYSQLPASSWORD "
                                + "as Reference Variables on THIS JobShare web service (not only on the MySQL service), then click Deploy.");
            } else {
                configMode = "db.properties";
                Properties properties = new Properties();

                try (InputStream input = DatabaseConnection.class
                        .getClassLoader()
                        .getResourceAsStream("db.properties")) {

                    if (input == null) {
                        throw new IllegalStateException(
                                "db.properties file not found on classpath and MYSQLHOST/MYSQL_URL is not set. "
                                        + "On Railway, set MYSQLHOST, MYSQLPORT, MYSQLDATABASE, MYSQLUSER, and MYSQLPASSWORD.");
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
                System.out.println("[JobShare DB] Configured via db.properties -> user=" + username);
            }
        } catch (Exception e) {
            initError = e.getMessage();
            System.err.println("[JobShare DB] Configuration failed: " + initError);
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        if (initError != null) {
            throw new SQLException("Database configuration error: " + initError);
        }
        return DriverManager.getConnection(url, username, password);
    }

    public static String getConfigMode() {
        return configMode;
    }

    public static String getInitError() {
        return initError;
    }

    private static String firstEnv(String primary, String fallback) {
        String v = trimToNull(System.getenv(primary));
        if (v != null) {
            return v;
        }
        return trimToNull(System.getenv(fallback));
    }

    private static String firstEnvRaw(String primary, String fallback) {
        String v = System.getenv(primary);
        if (v != null) {
            return v;
        }
        return System.getenv(fallback);
    }

    private static String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
