
package com.stafftrack;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/leave")
public class LeaveServlet extends HttpServlet {

    // ==========================================
    // GET: DISPLAY LEAVE APPLICATIONS
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String role = session.getAttribute("role") == null
                ? ""
                : session.getAttribute("role").toString().trim();

        boolean isAdmin =
                "HR".equalsIgnoreCase(role)
                || "MANAGER".equalsIgnoreCase(role);

        System.out.println("========== LEAVE DEBUG ==========");
        System.out.println("User ID: " + userId);
        System.out.println("Role: [" + role + "]");
        System.out.println("Is Admin: " + isAdmin);

        List<Map<String, Object>> leaveList = new ArrayList<>();

        String sql;

        // HR and MANAGER can view all employee applications
        if (isAdmin) {

            sql = "SELECT l.leave_id, l.user_id, u.full_name, "
                + "l.leave_type, l.start_date, l.end_date, "
                + "l.reason, l.status "
                + "FROM leave_reports l "
                + "INNER JOIN users u ON l.user_id = u.user_id "
                + "ORDER BY l.applied_at DESC";

        } else {

            // EMPLOYEE can only view their own applications
            sql = "SELECT l.leave_id, l.user_id, u.full_name, "
                + "l.leave_type, l.start_date, l.end_date, "
                + "l.reason, l.status "
                + "FROM leave_reports l "
                + "INNER JOIN users u ON l.user_id = u.user_id "
                + "WHERE l.user_id = ? "
                + "ORDER BY l.applied_at DESC";
        }

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            System.out.println(
                "Database: " + connection.getCatalog()
            );

            if (!isAdmin) {
                statement.setInt(1, userId);
            }

            try (ResultSet result = statement.executeQuery()) {

                while (result.next()) {

                    Map<String, Object> row = new HashMap<>();

                    row.put("leave_id",
                            result.getInt("leave_id"));

                    row.put("user_id",
                            result.getInt("user_id"));

                    row.put("full_name",
                            result.getString("full_name"));

                    row.put("leave_type",
                            result.getString("leave_type"));

                    row.put("start_date",
                            result.getDate("start_date"));

                    row.put("end_date",
                            result.getDate("end_date"));

                    row.put("reason",
                            result.getString("reason"));

                    row.put("status",
                            result.getString("status"));

                    leaveList.add(row);
                }
            }

            System.out.println(
                "Leave Records Found: " + leaveList.size()
            );

            for (Map<String, Object> row : leaveList) {

                System.out.println(
                    "Leave ID: " + row.get("leave_id")
                    + " | Employee: " + row.get("full_name")
                    + " | Status: " + row.get("status")
                );
            }

            System.out.println("=================================");

            request.setAttribute("leaveList", leaveList);
            request.setAttribute("isAdmin", isAdmin);

            request.getRequestDispatcher("/leave.jsp")
                   .forward(request, response);

        } catch (SQLException e) {

            e.printStackTrace();

            throw new ServletException(
                "Unable to retrieve leave records.", e
            );
        }
    }


    // ==========================================
    // POST: SUBMIT OR REVIEW APPLICATION
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String role = session.getAttribute("role") == null
                ? ""
                : session.getAttribute("role").toString().trim();

        String action = request.getParameter("action");

        if (action == null) {
            response.sendRedirect(
                request.getContextPath() + "/leave"
            );
            return;
        }

        if ("apply".equals(action)) {

            if (!"EMPLOYEE".equalsIgnoreCase(role)) {
                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN
                );
                return;
            }

            applyLeave(request, response, userId);
            return;
        }

        if ("approve".equals(action) || "reject".equals(action)) {

            if (!"HR".equalsIgnoreCase(role)
                    && !"MANAGER".equalsIgnoreCase(role)) {

                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN
                );
                return;
            }

            reviewLeave(request, response, userId, action);
            return;
        }

        response.sendRedirect(
            request.getContextPath() + "/leave"
        );
    }


    // ==========================================
    // EMPLOYEE: APPLY LEAVE
    // ==========================================

    private void applyLeave(
            HttpServletRequest request,
            HttpServletResponse response,
            int userId
    ) throws IOException {

        String leaveType = request.getParameter("leaveType");
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        String reason = request.getParameter("reason");

        String contextPath = request.getContextPath();

        if (isBlank(leaveType)
                || isBlank(startDate)
                || isBlank(endDate)
                || isBlank(reason)) {

            response.sendRedirect(
                contextPath + "/leave?error=Please+complete+all+fields"
            );
            return;
        }

        java.sql.Date start;
        java.sql.Date end;

        try {

            start = java.sql.Date.valueOf(startDate);
            end = java.sql.Date.valueOf(endDate);

        } catch (IllegalArgumentException e) {

            response.sendRedirect(
                contextPath + "/leave?error=Invalid+date"
            );
            return;
        }

        if (end.before(start)) {

            response.sendRedirect(
                contextPath
                + "/leave?error=End+date+cannot+be+before+start+date"
            );
            return;
        }

        String sql =
            "INSERT INTO leave_reports "
            + "(user_id, leave_type, start_date, end_date, reason, status) "
            + "VALUES (?, ?, ?, ?, ?, 'PENDING')";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setInt(1, userId);
            statement.setString(2, leaveType.trim());
            statement.setDate(3, start);
            statement.setDate(4, end);
            statement.setString(5, reason.trim());

            int inserted = statement.executeUpdate();

            if (inserted > 0) {

                System.out.println(
                    "Leave application saved for user ID: " + userId
                );

                response.sendRedirect(
                    contextPath
                    + "/leave?message=Leave+application+submitted+successfully"
                );

            } else {

                response.sendRedirect(
                    contextPath
                    + "/leave?error=Unable+to+submit+application"
                );
            }

        } catch (SQLException e) {

            e.printStackTrace();

            response.sendRedirect(
                contextPath
                + "/leave?error=Database+error.+Please+try+again"
            );
        }
    }


    // ==========================================
    // HR / MANAGER: APPROVE OR REJECT
    // ==========================================

    private void reviewLeave(
            HttpServletRequest request,
            HttpServletResponse response,
            int reviewerId,
            String action
    ) throws IOException {

        String contextPath = request.getContextPath();

        String leaveIdValue = request.getParameter("leaveId");

        if (isBlank(leaveIdValue)) {

            response.sendRedirect(
                contextPath + "/leave?error=Invalid+leave+record"
            );
            return;
        }

        int leaveId;

        try {

            leaveId = Integer.parseInt(leaveIdValue);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                contextPath + "/leave?error=Invalid+leave+record"
            );
            return;
        }

        String status =
            "approve".equals(action) ? "APPROVED" : "REJECTED";

        String sql =
            "UPDATE leave_reports "
            + "SET status = ?, reviewed_by = ?, "
            + "reviewed_at = CURRENT_TIMESTAMP "
            + "WHERE leave_id = ? AND status = 'PENDING'";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setString(1, status);
            statement.setInt(2, reviewerId);
            statement.setInt(3, leaveId);

            int updated = statement.executeUpdate();

            if (updated == 0) {

                response.sendRedirect(
                    contextPath
                    + "/leave?error=Application+already+reviewed+or+not+found"
                );
                return;
            }

            response.sendRedirect(
                contextPath
                + "/leave?message=Leave+application+"
                + status.toLowerCase()
                + "+successfully"
            );

        } catch (SQLException e) {

            e.printStackTrace();

            response.sendRedirect(
                contextPath
                + "/leave?error=Unable+to+update+application"
            );
        }
    }


    // ==========================================
    // VALIDATION
    // ==========================================

    private boolean isBlank(String value) {

        return value == null || value.trim().isEmpty();
    }
}
