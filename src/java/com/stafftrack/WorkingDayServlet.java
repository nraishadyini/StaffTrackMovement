
package com.stafftrack;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.DayOfWeek;
import java.time.LocalDate;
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

@WebServlet("/working-days")
public class WorkingDayServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String role = String.valueOf(session.getAttribute("role"));

        if (!isAuthorisedRole(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        List<Map<String, Object>> records = new ArrayList<>();

        String sql =
            "SELECT w.calculation_id, w.start_date, w.end_date, " +
            "w.total_working_days, w.calculated_at, u.full_name " +
            "FROM working_day_calculations w " +
            "JOIN users u ON w.calculated_by = u.user_id " +
            "ORDER BY w.calculated_at DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> row = new HashMap<>();

                row.put("calculation_id",
                        rs.getInt("calculation_id"));

                row.put("full_name",
                        rs.getString("full_name"));

                row.put("start_date",
                        rs.getDate("start_date"));

                row.put("end_date",
                        rs.getDate("end_date"));

                row.put("total_working_days",
                        rs.getInt("total_working_days"));

                row.put("calculated_at",
                        rs.getTimestamp("calculated_at"));

                records.add(row);
            }

        } catch (Exception e) {
            throw new ServletException(
                "Unable to load working-day calculation records.", e);
        }

        request.setAttribute("records", records);

        request.getRequestDispatcher("/workingDayCalculation.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String role = String.valueOf(session.getAttribute("role"));

        if (!isAuthorisedRole(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Object sessionUserId = session.getAttribute("userId");

        if (!(sessionUserId instanceof Integer)) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        int userId = (Integer) sessionUserId;

        String startValue = request.getParameter("startDate");
        String endValue = request.getParameter("endDate");

        if (startValue == null || endValue == null ||
            startValue.trim().isEmpty() ||
            endValue.trim().isEmpty()) {

            redirectWithMessage(request, response, "error",
                    "Please select both start and end dates.");
            return;
        }

        LocalDate start;
        LocalDate end;

        try {
            start = LocalDate.parse(startValue);
            end = LocalDate.parse(endValue);

        } catch (RuntimeException e) {

            redirectWithMessage(request, response, "error",
                    "Invalid date. Please select valid dates.");
            return;
        }

        if (end.isBefore(start)) {

            redirectWithMessage(request, response, "error",
                    "End date cannot be earlier than start date.");
            return;
        }

        int totalWorkingDays = calculateWorkingDays(start, end);

        String sql =
            "INSERT INTO working_day_calculations " +
            "(calculated_by, start_date, end_date, total_working_days) " +
            "VALUES (?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setDate(2, Date.valueOf(start));
            ps.setDate(3, Date.valueOf(end));
            ps.setInt(4, totalWorkingDays);

            ps.executeUpdate();

        } catch (Exception e) {

            throw new ServletException(
                "Unable to save the working-day calculation.", e);
        }

        redirectWithMessage(request, response, "message",
                "Calculation completed. Total working days: "
                + totalWorkingDays + ".");
    }

    private boolean isAuthorisedRole(String role) {

        return "HR".equalsIgnoreCase(role)
                || "MANAGER".equalsIgnoreCase(role);
    }

    private void redirectWithMessage(
            HttpServletRequest request,
            HttpServletResponse response,
            String parameter,
            String message) throws IOException {

        String encoded = URLEncoder.encode(
                message, StandardCharsets.UTF_8.name());

        response.sendRedirect(
            request.getContextPath() +
            "/working-days?" + parameter + "=" + encoded);
    }

    /*
     * Working day calculation:
     * Monday to Friday = Working days
     * Saturday and Sunday = Non-working days
     * Both start date and end date are included.
     */
    private int calculateWorkingDays(
            LocalDate start, LocalDate end) {

        int total = 0;

        for (LocalDate date = start;
             !date.isAfter(end);
             date = date.plusDays(1)) {

            DayOfWeek day = date.getDayOfWeek();

            if (day != DayOfWeek.SATURDAY &&
                day != DayOfWeek.SUNDAY) {

                total++;
            }
        }

        return total;
    }
}
