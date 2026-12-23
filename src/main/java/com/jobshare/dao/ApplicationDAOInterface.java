
package com.jobshare.dao;

import com.jobshare.model.Application;
import com.jobshare.model.ApplicationStatusHistory;
import com.jobshare.exception.DuplicateApplicationException;
import com.jobshare.exception.DatabaseOperationException;

import java.util.List;
import java.util.Map;

public interface ApplicationDAOInterface {

    boolean applyForJob(int jobId, int seekerId)
            throws DuplicateApplicationException, DatabaseOperationException;

    List<Application> getApplicationsByJob(int jobId);

    List<Application> getApplicationsBySeeker(int seekerId);

    Map<Integer, String> getAppliedStatusMapBySeeker(int seekerId);

    boolean updateApplicationStatus(int applicationId, String status);

    boolean updateApplicationStatus(int applicationId, int employerId, String status);

    List<ApplicationStatusHistory> getHistoryByJob(int jobId);

    List<ApplicationStatusHistory> getHistoryBySeeker(int seekerId);

    Map<String, Integer> getSeekerApplicationSummary(int seekerId);
}
