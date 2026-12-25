
package com.stafftrack;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/movement")
public class MovementServlet extends HttpServlet {

    @Override
    protected void doGet(
        HttpServletRequest request,
        HttpServletResponse response
    ) throws ServletException, IOException {

        Integer userId = (Integer)
            request.getSession().getAttribute("userId");

        if (userId == null) {
            response.sendRedirect(
                request.getContextPath() + "/login.jsp");
            return;
        }

        List<Map<String, Object>> rows = new ArrayList<>();

        String sql =
            "SELECT movement_id, destination, purpose, " +
            "departure_time, expected_return, actual_return " +
            "FROM staff_movements " +
            "WHERE user_id = ? " +
            "ORDER BY departure_time DESC";

        try (
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql)
        ) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> row =
                        new LinkedHashMap<>();

                    row.put("movement_id",
                        rs.getInt("movement_id"));

                    row.put("destination",
                        rs.getString("destination"));

                    row.put("purpose",
                        rs.getString("purpose"));

                    row.put("departure_time",
                        rs.getTimestamp("departure_time"));

                    row.put("expected_return",
                        rs.getTimestamp("expected_return"));

                    row.put("actual_return",
                        rs.getTimestamp("actual_return"));

                    rows.add(row);
                }
            }

        } catch (Exception e) {
            throw new ServletException(
                "Unable to retrieve movement records.", e);
        }

        request.setAttribute("rows", rows);

        HttpSession session = request.getSession();

        Object message = session.getAttribute("movementMessage");

        if (message != null) {
            request.setAttribute("message", message);
            session.removeAttribute("movementMessage");
        }

        Object error = session.getAttribute("movementError");

        if (error != null) {
            request.setAttribute("error", error);
            session.removeAttribute("movementError");
        }

        request.getRequestDispatcher("/movement.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(
        HttpServletRequest request,
        HttpServletResponse response
    ) throws ServletException, IOException {

        Integer userId = (Integer)
            request.getSession().getAttribute("userId");

        if (userId == null) {
            response.sendRedirect(
                request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        HttpSession session = request.getSession();

        try (Connection con = DBConnection.getConnection()) {

            if ("submit".equals(action)) {

                String destination =
                    request.getParameter("destination");

                String purpose =
                    request.getParameter("purpose");

                String expectedReturn =
                    request.getParameter("expectedReturn");

                if (destination == null ||
                    destination.trim().isEmpty() ||
                    purpose == null ||
                    purpose.trim().isEmpty() ||
                    expectedReturn == null ||
                    expectedReturn.trim().isEmpty()) {

                    session.setAttribute(
                        "movementError",
                        "Please complete all movement information.");

                } else {

                    LocalDateTime returnDateTime =
                        LocalDateTime.parse(expectedReturn);

                    if (!returnDateTime.isAfter(
                        LocalDateTime.now())) {

                        session.setAttribute(
                            "movementError",
                            "Expected return must be in the future.");

                    } else {

                        String sql =
                            "INSERT INTO staff_movements " +
                            "(user_id, destination, purpose, " +
                            "departure_time, expected_return) " +
                            "VALUES (?, ?, ?, NOW(), ?)";

                        try (PreparedStatement ps =
                            con.prepareStatement(sql)) {

                            ps.setInt(1, userId);
                            ps.setString(2, destination.trim());
                            ps.setString(3, purpose.trim());
                            ps.setTimestamp(
                                4, Timestamp.valueOf(returnDateTime));

                            ps.executeUpdate();

                            session.setAttribute(
                                "movementMessage",
                                "Staff movement recorded successfully.");
                        }
                    }
                }

            } else if ("return".equals(action)) {

                String id = request.getParameter("id");

                if (id == null || !id.matches("\\d+")) {

                    session.setAttribute(
                        "movementError",
                        "Invalid movement record.");

                } else {

                    String sql =
                        "UPDATE staff_movements " +
                        "SET actual_return = NOW() " +
                        "WHERE movement_id = ? " +
                        "AND user_id = ? " +
                        "AND actual_return IS NULL";

                    try (PreparedStatement ps =
                        con.prepareStatement(sql)) {

                        ps.setInt(1, Integer.parseInt(id));
                        ps.setInt(2, userId);

                        if (ps.executeUpdate() > 0) {

                            session.setAttribute(
                                "movementMessage",
                                "Return time recorded successfully.");

                        } else {

                            session.setAttribute(
                                "movementError",
                                "Movement record not found or already returned.");
                        }
                    }
                }

            } else {

                session.setAttribute(
                    "movementError",
                    "Invalid movement action.");
            }

        } catch (Exception e) {

            throw new ServletException(
                "Unable to process staff movement.", e);
        }

        response.sendRedirect(
            request.getContextPath() + "/movement");
    }
}
