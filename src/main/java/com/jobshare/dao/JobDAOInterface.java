
package com.jobshare.dao;

import com.jobshare.model.Job;
import java.util.List;

public interface JobDAOInterface {

    boolean addJob(Job job);

    List<Job> getAllOpenJobs();

    List<Job> getJobsByEmployer(int employerId);

}
