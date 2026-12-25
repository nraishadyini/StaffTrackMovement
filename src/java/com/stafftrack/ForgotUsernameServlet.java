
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

@WebServlet("/forgot-username")
public class ForgotUsernameServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");

        if (email == null || email.trim().isEmpty()) {
            request.setAttribute("message",
                    "Please enter your registered email address.");
            request.getRequestDispatcher("/forgot-username.jsp")
                    .forward(request, response);
            return;
        }

        email = email.trim();

        try (Connection conn = DBConnection.getConnection()) {

            String sql = "SELECT username FROM users WHERE email = ? AND active = 1";

            try (PreparedStatement ps = conn.prepareStatement(sql)) {

                ps.setString(1, email);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        // Email sending will be connected in the next step.
                        request.setAttribute("message",
                                "Your account was found. Email delivery will be configured next.");
                    } else {
                        request.setAttribute("message",
                                "If an account is associated with this email, instructions will be sent.");
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();

            request.setAttribute("message",
                    "Unable to process your request. Please try again later.");
        }

        request.getRequestDispatcher("/forgot-username.jsp")
                .forward(request, response);
    }
}
