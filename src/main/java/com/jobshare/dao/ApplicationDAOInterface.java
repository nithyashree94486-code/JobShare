
package com.jobshare.dao;

import com.jobshare.model.Application;
import com.jobshare.exception.DuplicateApplicationException;
import com.jobshare.exception.DatabaseOperationException;

import java.util.List;

public interface ApplicationDAOInterface {

    boolean applyForJob(int jobId, int seekerId)
            throws DuplicateApplicationException, DatabaseOperationException;

    List<Application> getApplicationsByJob(int jobId);

    boolean updateApplicationStatus(int applicationId, String status);
}
