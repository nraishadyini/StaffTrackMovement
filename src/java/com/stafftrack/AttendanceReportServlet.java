
package com.stafftrack;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Date;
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

@WebServlet("/reports")
public class AttendanceReportServlet extends HttpServlet {

    // Display attendance report page
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String role = String.valueOf(session.getAttribute("role"));

        if (!role.equalsIgnoreCase("HR")
                && !role.equalsIgnoreCase("MANAGER")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        request.getRequestDispatcher("attendanceReport.jsp")
               .forward(request, response);
    }

    // Generate attendance report
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String role = String.valueOf(session.getAttribute("role"));

        if (!role.equalsIgnoreCase("HR")
                && !role.equalsIgnoreCase("MANAGER")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");

        if (startDate == null || endDate == null
                || startDate.trim().isEmpty()
                || endDate.trim().isEmpty()) {

            response.sendRedirect("reports?error=Please select both dates");
            return;
        }

        try {
            Date start = Date.valueOf(startDate);
            Date end = Date.valueOf(endDate);

            if (end.before(start)) {
                response.sendRedirect(
                    "reports?error=End date cannot be before start date");
                return;
            }

            try (Connection conn = DBConnection.getConnection()) {

                // Save report generation history
                String insertSQL =
                    "INSERT INTO attendance_reports " +
                    "(generated_by, start_date, end_date) " +
                    "VALUES (?, ?, ?)";

                try (PreparedStatement ps =
                        conn.prepareStatement(insertSQL)) {

                    ps.setInt(1, userId);
                    ps.setDate(2, start);
                    ps.setDate(3, end);
                    ps.executeUpdate();
                }

                // Retrieve attendance records with calculated status
                String selectSQL =
                    "SELECT a.attendance_id, u.full_name, " +
                    "a.clock_in, a.clock_out, " +
                    "CASE " +
                    "WHEN a.clock_out IS NOT NULL THEN 'OUT' " +
                    "WHEN EXISTS ( " +
                    "    SELECT 1 FROM break_records b " +
                    "    WHERE b.attendance_id = a.attendance_id " +
                    "    AND b.break_start IS NOT NULL " +
                    "    AND b.break_end IS NULL " +
                    ") THEN 'ON BREAK' " +
                    "ELSE 'IN' " +
                    "END AS display_status " +
                    "FROM attendances a " +
                    "JOIN users u ON a.user_id = u.user_id " +
                    "WHERE DATE(a.clock_in) BETWEEN ? AND ? " +
                    "ORDER BY a.clock_in ASC";

                List<Map<String, Object>> reportList =
                    new ArrayList<>();

                try (PreparedStatement ps =
                        conn.prepareStatement(selectSQL)) {

                    ps.setDate(1, start);
                    ps.setDate(2, end);

                    try (ResultSet rs = ps.executeQuery()) {

                        while (rs.next()) {

                            Map<String, Object> row =
                                new HashMap<>();

                            row.put("attendance_id",
                                    rs.getInt("attendance_id"));

                            row.put("full_name",
                                    rs.getString("full_name"));

                            row.put("clock_in",
                                    rs.getTimestamp("clock_in"));

                            row.put("clock_out",
                                    rs.getTimestamp("clock_out"));

                            row.put("status",
                                    rs.getString("display_status"));

                            reportList.add(row);
                        }
                    }
                }

                request.setAttribute("reportList", reportList);
                request.setAttribute("startDate", startDate);
                request.setAttribute("endDate", endDate);

                request.getRequestDispatcher("attendanceReport.jsp")
                       .forward(request, response);
            }

        } catch (IllegalArgumentException e) {
            response.sendRedirect("reports?error=Invalid date format");
        } catch (Exception e) {
            throw new ServletException(
                "Unable to generate attendance report.", e);
        }
    }
}
