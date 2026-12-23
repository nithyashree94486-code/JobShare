package com.jobshare.servlet;

import com.jobshare.util.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Safe, non-secret diagnostic endpoint for verifying deployment health,
 * environment variable presence (never values), and database schema status.
 */
@WebServlet("/health")
public class HealthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/plain;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("JobShare Health Check (v2.1)");
        out.println("configMode: " + DatabaseConnection.getConfigMode());
        out.println("initError: " + (DatabaseConnection.getInitError() == null ? "none" : DatabaseConnection.getInitError()));

        // Env var presence only (never print values or secrets)
        String[] envKeys = {
                "RAILWAY_ENVIRONMENT", "RAILWAY_SERVICE_NAME",
                "MYSQLHOST", "MYSQLPORT", "MYSQLDATABASE", "MYSQLUSER", "MYSQLPASSWORD",
                "MYSQL_HOST", "MYSQL_PORT", "MYSQL_DATABASE", "MYSQL_USER", "MYSQL_PASSWORD",
                "MYSQL_URL", "DATABASE_URL"
        };
        out.println("\n[Env Vars]");
        for (String key : envKeys) {
            String val = System.getenv(key);
            if (key.startsWith("RAILWAY_")) {
                out.println(key + ": " + (val == null ? "UNSET" : val));
            } else {
                String state = (val == null) ? "UNSET (null)" : (val.trim().isEmpty() ? "EMPTY (unresolved reference?)" : "SET");
                out.println(key + ": " + state);
            }
        }

        out.println("\n[Database]");
        try (Connection conn = DatabaseConnection.getConnection()) {
            out.println("connection: OK");
            out.println("catalog: " + conn.getCatalog());
            out.println("server: " + conn.getMetaData().getDatabaseProductVersion());

            try (Statement st = conn.createStatement()) {
                out.println("\n[Tables & Views]");
                try (ResultSet rs = st.executeQuery("SHOW FULL TABLES")) {
                    while (rs.next()) {
                        out.println("- " + rs.getString(1) + " [" + rs.getString(2) + "]");
                    }
                }

                out.println("\n[Row Counts]");
                String[] tables = {
                        "users", "employer_profiles", "job_seeker_profiles",
                        "jobs", "applications", "application_status_history"
                };
                for (String t : tables) {
                    try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM `" + t + "`")) {
                        if (rs.next()) {
                            out.println(t + ": " + rs.getInt(1));
                        }
                    } catch (SQLException e) {
                        out.println(t + ": ERROR (" + e.getMessage() + ")");
                    }
                }

                out.println("\n[Stored Procedures]");
                try (ResultSet rs = st.executeQuery("SHOW PROCEDURE STATUS WHERE Db = DATABASE()")) {
                    while (rs.next()) {
                        out.println("- " + rs.getString("Name"));
                    }
                }

                out.println("\n[Triggers]");
                try (ResultSet rs = st.executeQuery("SHOW TRIGGERS")) {
                    while (rs.next()) {
                        out.println("- " + rs.getString("Trigger") + " ON " + rs.getString("Table"));
                    }
                }
            }
        } catch (SQLException e) {
            response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            out.println("connection: FAILED");
            out.println("sqlState: " + e.getSQLState());
            out.println("errorCode: " + e.getErrorCode());
            out.println("message: " + e.getMessage());
        }
    }
}
