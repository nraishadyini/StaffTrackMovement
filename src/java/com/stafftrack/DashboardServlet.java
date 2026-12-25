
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

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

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
            "SELECT a.clock_in, a.clock_out, a.status, " +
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

                    String dbStatus = rs.getString("status");

                    if (rs.getTimestamp("clock_out") != null) {
                        status = "CLOCKED OUT";

                    } else if (
                        rs.getTimestamp("break_start") != null &&
                        rs.getTimestamp("break_end") == null
                    ) {
                        status = "ON BREAK";

                    } else if ("OUTSIDE WORKING".equalsIgnoreCase(dbStatus)) {
                        status = "OUTSIDE WORKING";

                    } else if ("SIGNED OFF".equalsIgnoreCase(dbStatus)) {
                        status = "SIGNED OFF";

                    } else if (rs.getTimestamp("clock_in") != null) {
                        status = "CLOCKED IN";
                    }
                }
            }

        } catch (Exception e) {
            throw new ServletException(
                "Unable to retrieve dashboard information.", e);
        }

        request.setAttribute("attendanceStatus", status);

        request.getRequestDispatcher("/dashboard.jsp")
               .forward(request, response);
    }
}
