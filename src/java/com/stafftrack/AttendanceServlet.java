
package com.stafftrack;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/attendance")
public class AttendanceServlet extends HttpServlet {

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

        String status = "NOT CLOCKED IN";

        String sql =
            "SELECT a.attendance_id, a.clock_in, a.clock_out, " +
            "b.break_start, b.break_end " +
            "FROM attendances a " +
            "LEFT JOIN break_records b " +
            "ON a.attendance_id = b.attendance_id " +
            "WHERE a.user_id = ? " +
            "AND DATE(a.clock_in) = CURDATE() " +
            "ORDER BY b.break_id DESC LIMIT 1";

        try (
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql)
        ) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    request.setAttribute(
                        "clockIn", rs.getString("clock_in"));

                    request.setAttribute(
                        "clockOut", rs.getString("clock_out"));

                    request.setAttribute(
                        "breakStart", rs.getString("break_start"));

                    request.setAttribute(
                        "breakEnd", rs.getString("break_end"));

                    if (rs.getTimestamp("clock_out") != null) {
                        status = "CLOCKED OUT";

                    } else if (
                        rs.getTimestamp("break_start") != null &&
                        rs.getTimestamp("break_end") == null
                    ) {
                        status = "ON BREAK";

                    } else {
                        status = "CLOCKED IN";
                    }
                }

            }

        } catch (Exception e) {
            throw new ServletException(
                "Unable to retrieve attendance records.", e);
        }

        request.setAttribute("attendanceStatus", status);

        request.getRequestDispatcher("/attendance.jsp")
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
        String message = "";

        try (Connection con = DBConnection.getConnection()) {

            con.setAutoCommit(false);

            try {

                if ("clockIn".equals(action)) {

                    String check =
                        "SELECT attendance_id FROM attendances " +
                        "WHERE user_id = ? " +
                        "AND DATE(clock_in) = CURDATE()";

                    try (PreparedStatement ps =
                        con.prepareStatement(check)) {

                        ps.setInt(1, userId);

                        try (ResultSet rs = ps.executeQuery()) {

                            if (rs.next()) {

                                message =
                                    "Attendance already exists today.";

                            } else {

                                String insert =
                                    "INSERT INTO attendances " +
                                    "(user_id, clock_in) " +
                                    "VALUES (?, NOW())";

                                try (PreparedStatement add =
                                    con.prepareStatement(
                                        insert,
                                        Statement.RETURN_GENERATED_KEYS
                                    )) {

                                    add.setInt(1, userId);
                                    add.executeUpdate();

                                    message = "Clock In successful.";
                                }
                            }
                        }
                    }

                } else if ("startBreak".equals(action)) {

                    int attendanceId =
                        getTodayAttendanceId(con, userId);

                    if (attendanceId == -1) {

                        message =
                            "Please Clock In before starting your break.";

                    } else if (isClockedOut(con, attendanceId)) {

                        message = "You have already Clocked Out.";

                    } else if (hasOpenBreak(con, attendanceId)) {

                        message = "You are already on break.";

                    } else {

                        String insert =
                            "INSERT INTO break_records " +
                            "(attendance_id, break_start) " +
                            "VALUES (?, NOW())";

                        try (PreparedStatement ps =
                            con.prepareStatement(insert)) {

                            ps.setInt(1, attendanceId);
                            ps.executeUpdate();

                            message = "Break started successfully.";
                        }
                    }

                } else if ("endBreak".equals(action)) {

                    int attendanceId =
                        getTodayAttendanceId(con, userId);

                    if (attendanceId == -1) {

                        message = "No attendance record found.";

                    } else {

                        String update =
                            "UPDATE break_records " +
                            "SET break_end = NOW() " +
                            "WHERE attendance_id = ? " +
                            "AND break_end IS NULL " +
                            "ORDER BY break_id DESC LIMIT 1";

                        try (PreparedStatement ps =
                            con.prepareStatement(update)) {

                            ps.setInt(1, attendanceId);

                            if (ps.executeUpdate() > 0) {
                                message =
                                    "Break ended successfully.";
                            } else {
                                message =
                                    "No active break found.";
                            }
                        }
                    }

                } else if ("clockOut".equals(action)) {

                    int attendanceId =
                        getTodayAttendanceId(con, userId);

                    if (attendanceId == -1) {

                        message = "Please Clock In first.";

                    } else if (isClockedOut(con, attendanceId)) {

                        message = "You have already Clocked Out.";

                    } else if (hasOpenBreak(con, attendanceId)) {

                        message =
                            "Please end your break before Clock Out.";

                    } else {

                        String update =
                            "UPDATE attendances " +
                            "SET clock_out = NOW() " +
                            "WHERE attendance_id = ? " +
                            "AND clock_out IS NULL";

                        try (PreparedStatement ps =
                            con.prepareStatement(update)) {

                            ps.setInt(1, attendanceId);

                            if (ps.executeUpdate() > 0) {
                                message =
                                    "Clock Out successful.";
                            } else {
                                message =
                                    "Unable to Clock Out.";
                            }
                        }
                    }

                } else {

                    message = "Invalid attendance action.";
                }

                con.commit();

            } catch (Exception e) {
                con.rollback();
                throw e;

            } finally {
                con.setAutoCommit(true);
            }

        } catch (Exception e) {
            throw new ServletException(
                "Unable to process attendance action.", e);
        }

        request.getSession().setAttribute(
            "attendanceMessage", message);

        response.sendRedirect(
            request.getContextPath() + "/attendance");
    }

    private int getTodayAttendanceId(
        Connection con,
        int userId
    ) throws Exception {

        String sql =
            "SELECT attendance_id FROM attendances " +
            "WHERE user_id = ? " +
            "AND DATE(clock_in) = CURDATE() " +
            "ORDER BY attendance_id DESC LIMIT 1";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getInt("attendance_id");
                }
            }
        }

        return -1;
    }

    private boolean hasOpenBreak(
        Connection con,
        int attendanceId
    ) throws Exception {

        String sql =
            "SELECT break_id FROM break_records " +
            "WHERE attendance_id = ? " +
            "AND break_end IS NULL LIMIT 1";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, attendanceId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private boolean isClockedOut(
        Connection con,
        int attendanceId
    ) throws Exception {

        String sql =
            "SELECT attendance_id FROM attendances " +
            "WHERE attendance_id = ? " +
            "AND clock_out IS NOT NULL";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, attendanceId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
}
