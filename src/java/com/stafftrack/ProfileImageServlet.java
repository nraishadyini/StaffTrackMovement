
package com.stafftrack;

import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/profile-image")
public class ProfileImageServlet extends HttpServlet {

    private static final String UPLOAD_DIR =
        System.getProperty("user.home") + "/StaffTrackMovementUploads";

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String sql = "SELECT profile_picture FROM users WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (!rs.next()) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }

                String filename = rs.getString("profile_picture");

                if (filename == null || filename.trim().isEmpty()) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }

                if (!filename.matches("[a-fA-F0-9-]+\\.(jpg|jpeg|png)")) {
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                    return;
                }

                Path imagePath = Paths.get(UPLOAD_DIR, filename)
                                      .normalize();

                if (!Files.exists(imagePath)
                        || !Files.isRegularFile(imagePath)) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }

                String contentType = filename.toLowerCase().endsWith(".png")
                    ? "image/png"
                    : "image/jpeg";

                response.setContentType(contentType);
                response.setHeader("Cache-Control", "no-cache");

                try (OutputStream output = response.getOutputStream()) {
                    Files.copy(imagePath, output);
                }
            }

        } catch (Exception e) {
            throw new ServletException("Unable to load profile image.", e);
        }
    }
}
