package com.jobshare.dao;

import com.jobshare.model.Job;
import com.jobshare.util.DatabaseConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.util.ArrayList;
import java.util.List;

public class JobDAO implements JobDAOInterface {

    // Add a new job
    public boolean addJob(Job job) {

        String sql = "insert into jobs (employer_id, job_title, " +
                "job_description, location, salary, first_shift_start, " +
                "first_shift_end, second_shift_start, second_shift_end) " +
                "values (?, ?, ?, ?, ?, ?, ?, ?, ?)";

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

    // Get all open jobs
    public List<Job> getAllOpenJobs() {

        List<Job> jobs = new ArrayList<>();

        String sql = "select * from jobs where status = 'open' order by posted_at desc";

        try (Connection connection = DatabaseConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql);
                ResultSet result = statement.executeQuery()) {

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

                jobs.add(job);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return jobs;
    }

    // Get jobs posted by a particular employer
    public List<Job> getJobsByEmployer(int employerId) {

        List<Job> jobs = new ArrayList<>();

        String sql = "select * from jobs where employer_id = ? order by posted_at desc";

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

                    jobs.add(job);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return jobs;
    }
}
