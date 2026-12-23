
package com.jobshare.dao;

import com.jobshare.model.EmployerStats;
import com.jobshare.model.Job;
import java.util.List;

public interface JobDAOInterface {

    boolean addJob(Job job);

    List<Job> getAllOpenJobs();

    List<Job> searchOpenJobs(String keyword, String location);

    List<Job> getRecommendedUnappliedJobs(int seekerId);

    List<Job> getJobsByEmployer(int employerId);

    Job getJobById(int jobId);

    EmployerStats getEmployerStats(int employerId);

    boolean updateJobStatus(int jobId, int employerId, String status);

}
