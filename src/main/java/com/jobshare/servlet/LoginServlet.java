
package com.jobshare.servlet;

import com.jobshare.dao.UserDAO;
import com.jobshare.model.User;
import com.jobshare.exception.InvalidLoginException;
import com.jobshare.exception.DatabaseOperationException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() {
        userDAO = new UserDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || email.trim().isEmpty()
                || password == null || password.isEmpty()) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp?error=empty");
            return;
        }

        try {

            User user = userDAO.login(email.trim().toLowerCase(), password);

            HttpSession session = request.getSession();
            session.setAttribute("loggedInUser", user);

            response.sendRedirect(
                    request.getContextPath() + "/" + user.getDashboardPath());

        } catch (InvalidLoginException e) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp?error=invalid");

        } catch (DatabaseOperationException e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp?error=database");
        }
    }
}
