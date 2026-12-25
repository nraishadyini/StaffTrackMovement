
package com.stafftrack;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.Base64;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import java.util.Properties;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {

    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");

        String message = "If an account is associated with this email, "
                + "a password reset link will be sent.";

        if (email == null || email.trim().isEmpty()) {
            request.setAttribute("message",
                    "Please enter your registered email address.");
            request.getRequestDispatcher("/forgot-password.jsp")
                    .forward(request, response);
            return;
        }

        email = email.trim();

        try (Connection conn = DBConnection.getConnection()) {

            String sql = "SELECT user_id FROM users "
                    + "WHERE email = ? AND active = 1";

            try (PreparedStatement ps = conn.prepareStatement(sql)) {

                ps.setString(1, email);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        int userId = rs.getInt("user_id");

                        // Generate secure random token
                        byte[] randomBytes = new byte[32];
                        new SecureRandom().nextBytes(randomBytes);

                        String token = Base64.getUrlEncoder()
                                .withoutPadding()
                                .encodeToString(randomBytes);

                        String tokenHash = sha256(token);

                        LocalDateTime expiry =
                                LocalDateTime.now().plusMinutes(15);

                        String insertSQL =
                                "INSERT INTO password_reset_tokens "
                                + "(user_id, token_hash, expires_at, used) "
                                + "VALUES (?, ?, ?, 0)";

                        try (PreparedStatement insert =
                                conn.prepareStatement(insertSQL)) {

                            insert.setInt(1, userId);
                            insert.setString(2, tokenHash);
                            insert.setTimestamp(3,
                                    Timestamp.valueOf(expiry));

                            insert.executeUpdate();
                        }

                        String resetLink =
                                request.getScheme() + "://"
                                + request.getServerName() + ":"
                                + request.getServerPort()
                                + request.getContextPath()
                                + "/reset-password.jsp?token="
                                + URLEncoder.encode(token,
                                        StandardCharsets.UTF_8.name());

                        sendEmail(email, resetLink);
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("message", message);

        request.getRequestDispatcher("/forgot-password.jsp")
                .forward(request, response);
    }

    private String sha256(String input) throws Exception {

        MessageDigest digest = MessageDigest.getInstance("SHA-256");

        byte[] hash = digest.digest(
                input.getBytes(StandardCharsets.UTF_8));

        StringBuilder hex = new StringBuilder();

        for (byte b : hash) {
            hex.append(String.format("%02x", b));
        }

        return hex.toString();
    }

    private void sendEmail(String recipient, String resetLink)
            throws Exception {

        String sender = System.getenv("STAFFTRACK_EMAIL");
        String appPassword =
                System.getenv("STAFFTRACK_APP_PASSWORD");

        if (sender == null || sender.trim().isEmpty()
                || appPassword == null || appPassword.trim().isEmpty()) {
            throw new Exception("Gmail environment variables are missing.");
        }

        Properties properties = new Properties();

        properties.put("mail.smtp.auth", "true");
        properties.put("mail.smtp.starttls.enable", "true");
        properties.put("mail.smtp.host", SMTP_HOST);
        properties.put("mail.smtp.port", SMTP_PORT);

        Session mailSession = Session.getInstance(
                properties,
                new Authenticator() {
                    @Override
                    protected PasswordAuthentication
                    getPasswordAuthentication() {
                        return new PasswordAuthentication(
                                sender, appPassword);
                    }
                });

        Message emailMessage = new MimeMessage(mailSession);

        emailMessage.setFrom(new InternetAddress(sender));
        emailMessage.setRecipients(
                Message.RecipientType.TO,
                InternetAddress.parse(recipient));

        emailMessage.setSubject(
                "StaffTrackMovement - Password Reset");

        emailMessage.setText(
                "Hello,\n\n"
                + "We received a request to reset your password.\n\n"
                + "Click the link below to reset your password:\n"
                + resetLink + "\n\n"
                + "This link will expire in 15 minutes.\n"
                + "If you did not request this, please ignore this email.");

        Transport.send(emailMessage);
    }
}
