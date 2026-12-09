
package com.jobshare.dao;

import com.jobshare.model.User;
import com.jobshare.exception.InvalidLoginException;
import com.jobshare.exception.DatabaseOperationException;

public interface UserDAOInterface {

    User login(String email, String password)
            throws InvalidLoginException, DatabaseOperationException;

}
