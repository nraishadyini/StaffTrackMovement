
package com.stafftrack;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebFilter(urlPatterns = {
    // Servlet URLs
    "/dashboard",
    "/attendance",
    "/movement",
    "/leave",
    "/reports",
    "/working-days",
    "/profile",

    // Direct JSP access
    "/dashboard.jsp",
    "/attendance.jsp",
    "/movement.jsp",
    "/leave.jsp",
    "/attendanceReport.jsp",
    "/workingDayCalculation.jsp",
    "/profile.jsp"
})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(
        ServletRequest request,
        ServletResponse response,
        FilterChain chain
    ) throws IOException, ServletException {

        HttpServletRequest req =
            (HttpServletRequest) request;

        HttpServletResponse res =
            (HttpServletResponse) response;

        HttpSession session = req.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            res.sendRedirect(
                req.getContextPath() + "/login.jsp"
            );

            return;
        }

        chain.doFilter(request, response);
    }
}
