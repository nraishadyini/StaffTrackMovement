
package com.stafftrack;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.UUID;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

@WebServlet("/profile")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 6 * 1024 * 1024
)
public class ProfileServlet extends HttpServlet {

    private static final String UPLOAD_DIR =
        System.getProperty("user.home") + "/StaffTrackMovementUploads";

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String sql =
            "SELECT username, full_name, email, role, profile_picture "
          + "FROM users WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    request.setAttribute("username",
                            rs.getString("username"));

                    request.setAttribute("fullName",
                            rs.getString("full_name"));

                    request.setAttribute("email",
                            rs.getString("email"));

                    request.setAttribute("role",
                            rs.getString("role"));

                    request.setAttribute("profilePicture",
                            rs.getString("profile_picture"));

                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
            }

            request.getRequestDispatcher("profile.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            throw new ServletException("Unable to load profile.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String fullName = getPartValue(request, "fullName");
        String email = getPartValue(request, "email");

        if (fullName == null || fullName.trim().isEmpty()) {
            response.sendRedirect("profile?error=Full name is required");
            return;
        }

        if (email == null || email.trim().isEmpty()) {
            response.sendRedirect("profile?error=Email is required");
            return;
        }

        String newPicture = null;

        try {

            Part filePart = request.getPart("profilePicture");

            if (filePart != null && filePart.getSize() > 0) {

                String submittedName = filePart.getSubmittedFileName();

                if (submittedName == null) {
                    response.sendRedirect("profile?error=Invalid image file");
                    return;
                }

                String extension = "";
                int dot = submittedName.lastIndexOf('.');

                if (dot >= 0) {
                    extension = submittedName.substring(dot).toLowerCase();
                }

                if (!extension.equals(".jpg")
                        && !extension.equals(".jpeg")
                        && !extension.equals(".png")) {

                    response.sendRedirect(
                        "profile?error=Only JPG, JPEG and PNG images are allowed");
                    return;
                }

                String contentType = filePart.getContentType();

                if (contentType == null
                        || (!contentType.equalsIgnoreCase("image/jpeg")
                        && !contentType.equalsIgnoreCase("image/png"))) {

                    response.sendRedirect(
                        "profile?error=Invalid image type");
                    return;
                }

                newPicture = UUID.randomUUID().toString() + extension;

                Path uploadPath = Paths.get(UPLOAD_DIR);
                Files.createDirectories(uploadPath);

                Path destination = uploadPath.resolve(newPicture);

                try (InputStream input = filePart.getInputStream()) {
                    Files.copy(input, destination);
                }
            }

            try (Connection conn = DBConnection.getConnection()) {

                String sql;

                if (newPicture != null) {
                    sql = "UPDATE users SET full_name = ?, email = ?, "
                        + "profile_picture = ? WHERE user_id = ?";
                } else {
                    sql = "UPDATE users SET full_name = ?, email = ? "
                        + "WHERE user_id = ?";
                }

                try (PreparedStatement ps = conn.prepareStatement(sql)) {

                    ps.setString(1, fullName.trim());
                    ps.setString(2, email.trim());

                    if (newPicture != null) {
                        ps.setString(3, newPicture);
                        ps.setInt(4, userId);
                    } else {
                        ps.setInt(3, userId);
                    }

                    ps.executeUpdate();
                }
            }

            response.sendRedirect(
                "profile?message=Profile updated successfully");

        } catch (IllegalStateException e) {

            response.sendRedirect(
                "profile?error=Image size must not exceed 5MB");

        } catch (Exception e) {
            throw new ServletException("Unable to update profile.", e);
        }
    }

    private String getPartValue(HttpServletRequest request, String name)
            throws IOException, ServletException {

        Part part = request.getPart(name);

        if (part == null) {
            return null;
        }

        try (InputStream input = part.getInputStream()) {
            return new String(
                input.readAllBytes(),
                java.nio.charset.StandardCharsets.UTF_8
            );
        }
    }
}
