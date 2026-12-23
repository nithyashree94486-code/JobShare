
package com.jobshare.dao;

import com.jobshare.model.Employer;
import com.jobshare.model.JobSeeker;

public interface RegistrationDAOInterface {

    boolean emailExists(String email);

    boolean registerEmployer(Employer employer);

    boolean registerJobSeeker(JobSeeker seeker);

}
