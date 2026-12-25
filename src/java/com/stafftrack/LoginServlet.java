
package com.stafftrack;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(
        HttpServletRequest request,
        HttpServletResponse response
    ) throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        if (username == null || password == null ||
            username.trim().isEmpty() || password.isEmpty()) {

            request.setAttribute("error",
                "Please enter username and password.");

            request.getRequestDispatcher("/login.jsp")
                   .forward(request, response);
            return;
        }

     String sql =
    "SELECT user_id, username, full_name, role, password_hash " +
    "FROM users WHERE username = ? AND active = 1";

        try (
            Connection connection = DBConnection.getConnection();
            PreparedStatement statement =
                connection.prepareStatement(sql)
        ) {

            statement.setString(1, username.trim());

            try (ResultSet result = statement.executeQuery()) {

                if (result.next()) {

                    String storedPassword =
                        result.getString("password_hash");

                    String enteredPassword =
                        PasswordUtil.sha256(password);

                    if (enteredPassword.equalsIgnoreCase(storedPassword)) {

                        HttpSession session = request.getSession();

                        session.setAttribute(
                            "userId", result.getInt("user_id"));

                        session.setAttribute(
                            "user", result.getString("username"));

                        session.setAttribute(
                            "fullName", result.getString("full_name"));

                        session.setAttribute(
                            "role", result.getString("role"));

                        response.sendRedirect(
                            request.getContextPath() + "/dashboard");

                        return;
                    }
                }

                request.setAttribute("error",
                    "Invalid username or password.");

                request.getRequestDispatcher("/login.jsp")
                       .forward(request, response);
            }

        } catch (Exception e) {
            throw new ServletException(
                "Unable to process login.", e);
        }
    }
}
