
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String role = String.valueOf(session.getAttribute("role"));

    if (!role.equalsIgnoreCase("HR") &&
        !role.equalsIgnoreCase("MANAGER")) {
        response.sendError(403);
        return;
    }

    String fullName = (String) session.getAttribute("fullName");

    if (fullName == null) {
        fullName = "User";
    }

    String initial = fullName.substring(0, 1).toUpperCase();

    List<Map<String, Object>> reportList =
        (List<Map<String, Object>>) request.getAttribute("reportList");

    boolean generated = reportList != null;

    if (reportList == null) {
        reportList = new ArrayList<>();
    }

    String startDate = (String) request.getAttribute("startDate");
    String endDate = (String) request.getAttribute("endDate");
    String error = request.getParameter("error");

    int total = reportList.size();
    int present = 0;
    int other = 0;

    for (Map<String,Object> item : reportList) {
        String status = String.valueOf(item.get("status"));

        if ("PRESENT".equalsIgnoreCase(status)) {
            present++;
        } else {
            other++;
        }
    }

    SimpleDateFormat fmt =
        new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Attendance Reports | StaffTrackMovement</title>

    <link rel="stylesheet" href="css/style.css">

    <style>

        /* TOPBAR */

        .topbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 18px 25px;
            background: #fff;
            border-radius: 14px;
            margin-bottom: 25px;
            box-shadow: 0 3px 12px rgba(0, 0, 0, 0.05);
        }

        .topbar-left {
            display: flex;
            align-items: center;
            gap: 15px;
            min-width: 0;
        }

        .topbar-title h1 {
            color: #702D3B;
            font-size: 25px;
            margin: 0 0 5px;
        }

        .topbar-title p {
            color: #777;
            font-size: 13px;
            margin: 0;
        }

        .topbar-user {
            display: flex;
            align-items: center;
            gap: 12px;
            flex-shrink: 0;
        }

        .user-avatar {
            width: 43px;
            height: 43px;
            border-radius: 50%;
            background: #702D3B;
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 17px;
            font-weight: bold;
        }

        .user-details {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .user-details strong {
            color: #333;
            font-size: 14px;
        }

        .user-details span {
            color: #888;
            font-size: 12px;
        }

        /* MOBILE MENU */

        .mobile-menu-btn {
            display: none;
            background: #702D3B;
            color: white;
            border: none;
            border-radius: 9px;
            padding: 10px 14px;
            font-size: 21px;
            cursor: pointer;
            line-height: 1;
        }

        .mobile-overlay {
            display: none;
        }

        /* REPORT HERO */

        .report-hero {
            background: linear-gradient(115deg, #702D3B, #965765);
            color: #fff;
            padding: 27px 30px;
            border-radius: 19px;
            margin-bottom: 22px;
            box-shadow: 0 13px 30px rgba(112, 45, 59, .15);
        }

        .report-hero small {
            color: #F1DADC;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            font-size: 10px;
            font-weight: 700;
        }

        .report-hero h2 {
            font: 800 25px Manrope, sans-serif;
            margin: 7px 0 5px;
        }

        .report-hero p {
            color: #F5E8E9;
            font-size: 13px;
        }

        /* REPORT STATISTICS */

        .report-stats {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 15px;
            margin: 18px 0 22px;
        }

        .report-stat {
            background: #fff;
            border: 1px solid #EDE4E1;
            border-radius: 15px;
            padding: 19px 21px;
            box-shadow: 0 8px 24px rgba(75, 38, 46, .045);
        }

        .report-stat span {
            font-size: 10px;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: #887B7D;
            font-weight: 700;
        }

        .report-stat strong {
            display: block;
            font: 800 27px Manrope, sans-serif;
            color: #702D3B;
            margin-top: 5px;
        }

        /* REPORT TOOLBAR */

        .report-toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            margin-bottom: 15px;
        }

        .report-toolbar h2 {
            font: 800 17px Manrope, sans-serif;
            color: #442D33;
        }

        .report-search {
            max-width: 260px;
            width: 100%;
            padding: 10px 13px;
            border: 1px solid #E5DAD8;
            border-radius: 10px;
            outline: none;
            box-sizing: border-box;
        }

        .report-search:focus {
            border-color: #702D3B;
            box-shadow: 0 0 0 3px rgba(112, 45, 59, .08);
        }

        /* STATUS */

        .status-pill {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 30px;
            font-size: 10px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: .4px;
            background: #F5EEE7;
            color: #795535;
        }

        .status-pill.present {
            background: #E8F4EF;
            color: #258568;
        }

        .status-pill.absent {
            background: #FBECEE;
            color: #B94C54;
        }

        /* TABLE */

        .table-container {
            width: 100%;
            overflow-x: auto;
        }

        #reportTable {
            width: 100%;
            min-width: 650px;
            border-collapse: collapse;
        }

        /* TABLET AND MOBILE */

        @media screen and (max-width: 768px) {

            body {
                overflow-x: hidden;
            }

            .sidebar {
                position: fixed;
                top: 0;
                left: -280px;
                width: 260px;
                height: 100vh;
                height: 100dvh;
                z-index: 1001;
                overflow-y: auto;
                transition: left 0.3s ease;
            }

            .sidebar.active {
                left: 0;
            }

            .mobile-overlay {
                position: fixed;
                inset: 0;
                background: rgba(0, 0, 0, 0.45);
                z-index: 1000;
            }

            .mobile-overlay.active {
                display: block;
            }

            .mobile-menu-btn {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
            }

            .main-content {
                margin-left: 0 !important;
                width: 100%;
                padding: 18px;
                box-sizing: border-box;
            }

            .topbar {
                display: flex;
                flex-wrap: wrap;
                justify-content: flex-start;
                padding: 16px;
                gap: 12px;
                margin-bottom: 20px;
            }

            .topbar-left {
                flex: 1;
                min-width: 0;
            }

            .topbar-title h1 {
                font-size: 22px;
            }

            .topbar-title p {
                font-size: 12px;
            }

            .topbar-user {
                width: 100%;
                padding-top: 10px;
                border-top: 1px solid #eee;
            }

            .user-avatar {
                width: 38px;
                height: 38px;
                font-size: 15px;
            }

            .report-hero {
                padding: 22px 18px;
                border-radius: 15px;
            }

            .report-hero h2 {
                font-size: 21px;
            }

            .report-hero p {
                line-height: 1.6;
            }

            .report-stats {
                grid-template-columns: 1fr;
                gap: 12px;
            }

            .report-stat {
                padding: 17px;
            }

            .report-stat strong {
                font-size: 24px;
            }

            .report-toolbar {
                align-items: flex-start;
                flex-direction: column;
            }

            .report-search {
                max-width: none;
            }

            .content-card {
                padding: 18px;
                border-radius: 14px;
            }

            .form-row {
                display: flex;
                flex-direction: column;
            }

            .form-group input {
                width: 100%;
                box-sizing: border-box;
            }
        }

        @media screen and (max-width: 380px) {

            .main-content {
                padding: 14px;
            }

            .topbar-title h1 {
                font-size: 20px;
            }

            .content-card {
                padding: 15px;
            }
        }

        /* PRINT */

        @media print {

            .sidebar,
            .topbar,
            .mobile-overlay,
            .mobile-menu-btn,
            .report-hero,
            .content-card form,
            .no-print {
                display: none !important;
            }

            .main-content {
                margin: 0 !important;
                padding: 10px !important;
                width: 100% !important;
            }

            body {
                background: white !important;
            }

            .content-card,
            .report-stat {
                box-shadow: none !important;
                border: 1px solid #ddd !important;
            }

            .report-stats {
                grid-template-columns: repeat(3, 1fr);
            }

            table {
                width: 100%;
                border-collapse: collapse;
            }

            th, td {
                border: 1px solid #ddd !important;
                padding: 8px !important;
            }
        }

    </style>
</head>

<body>

    <!-- MOBILE OVERLAY -->

    <div class="mobile-overlay"
         id="mobileOverlay"
         onclick="closeMenu()"></div>

    <!-- SIDEBAR -->

    <div class="sidebar" id="sidebar">

        <h2>StaffTrack</h2>

        <a href="dashboard">Dashboard</a>
        <a href="attendance">Attendance</a>
        <a href="movement">Staff Movement</a>
        <a href="leave">Leave Management</a>
        <a href="reports">Attendance Report</a>
        <a href="working-days">Working Day Calculation</a>
        <a href="profile">My Profile</a>
        <a href="logout">Logout</a>

    </div>

    <!-- MAIN CONTENT -->

    <div class="main-content">

        <!-- TOPBAR -->

        <div class="topbar">

            <div class="topbar-left">

                <button class="mobile-menu-btn"
                        type="button"
                        onclick="toggleMenu()"
                        aria-label="Open navigation menu"
                        aria-expanded="false"
                        id="menuButton">
                    &#9776;
                </button>

                <div class="topbar-title">
                    <h1>Attendance Reports</h1>
                    <p>Review and monitor employee attendance records.</p>
                </div>

            </div>

            <!-- USER INFORMATION -->

            <div class="topbar-user">

                <div class="user-avatar">
                    <%= initial %>
                </div>

                <div class="user-details">
                    <strong><%= fullName %></strong>
                    <span><%= role %></span>
                </div>

            </div>

        </div>

        <!-- REPORT HERO -->

        <section class="report-hero">

            <small>Workforce intelligence / UC-005</small>

            <h2>Attendance, clearly in view.</h2>

            <p>
                Generate a report for a selected period and
                review the attendance records in one place.
            </p>

        </section>

        <!-- ERROR MESSAGE -->

        <% if (error != null) { %>

            <div class="alert alert-error">
                <%= error %>
            </div>

        <% } %>

        <!-- DATE FILTER -->

        <section class="content-card">

            <h2>Choose reporting period</h2>

            <p style="color:#887B7D;font-size:12px;margin:-10px 0 20px">
                Select the date range you want to analyse.
            </p>

            <form action="reports" method="POST">

                <div class="form-row">

                    <div class="form-group">

                        <label for="startDate">Start date</label>

                        <input
                            type="date"
                            id="startDate"
                            name="startDate"
                            value="<%= startDate == null ? "" : startDate %>"
                            required
                        >

                    </div>

                    <div class="form-group">

                        <label for="endDate">End date</label>

                        <input
                            type="date"
                            id="endDate"
                            name="endDate"
                            value="<%= endDate == null ? "" : endDate %>"
                            required
                        >

                    </div>

                </div>

                <button type="submit" class="btn btn-primary">
                    Generate attendance report
                </button>

            </form>

        </section>

        <!-- REPORT RESULTS -->

        <% if (generated) { %>

            <!-- REPORT STATISTICS -->

            <div class="report-stats">

                <div class="report-stat">

                    <span>Total attendance records</span>

                    <strong><%= total %></strong>

                </div>

                <div class="report-stat">

                    <span>Present records</span>

                    <strong><%= present %></strong>

                </div>

                <div class="report-stat">

                    <span>Other statuses</span>

                    <strong><%= other %></strong>

                </div>

            </div>

            <!-- REPORT TABLE -->

            <section class="content-card">

                <div class="report-toolbar">

                    <div>

                        <h2>Report results</h2>

                        <p style="color:#887B7D;font-size:11px;margin-top:4px">
                            <%= startDate == null ? "" : startDate %>
                            to
                            <%= endDate == null ? "" : endDate %>
                        </p>

                    </div>

                    <div class="no-print"
                         style="display:flex;gap:8px;flex-wrap:wrap">

                        <input
                            class="report-search"
                            type="search"
                            id="staffSearch"
                            placeholder="Search employee..."
                            oninput="filterRows()"
                        >

                        <button
                            type="button"
                            class="btn btn-primary"
                            onclick="window.print()">

                            Print / Save PDF

                        </button>

                    </div>

                </div>

                <div class="table-container">

                    <table id="reportTable">

                        <thead>

                            <tr>
                                <th>#</th>
                                <th>Employee</th>
                                <th>Clock in</th>
                                <th>Clock out</th>
                                <th>Status</th>
                            </tr>

                        </thead>

                        <tbody>

                            <% if (reportList.isEmpty()) { %>

                                <tr>
                                    <td colspan="5" class="empty-message">
                                        No attendance records found for this period.
                                    </td>
                                </tr>

                            <% } else {

                                int index = 1;

                                for (Map<String,Object> row : reportList) {

                                    Object clockIn = row.get("clock_in");
                                    Object clockOut = row.get("clock_out");

                                    String status = String.valueOf(row.get("status"));

                                    String statusClass =
                                        "PRESENT".equalsIgnoreCase(status)
                                        ? "present"
                                        : ("ABSENT".equalsIgnoreCase(status)
                                            ? "absent"
                                            : "");

                            %>

                                <tr>

                                    <td><%= index++ %></td>

                                    <td>
                                        <strong>
                                            <%= row.get("full_name") %>
                                        </strong>
                                    </td>

                                    <td>
                                        <%= clockIn == null
                                            ? "—"
                                            : fmt.format(clockIn) %>
                                    </td>

                                    <td>
                                        <%= clockOut == null
                                            ? "—"
                                            : fmt.format(clockOut) %>
                                    </td>

                                    <td>
                                        <span class="status-pill <%= statusClass %>">
                                            <%= status %>
                                        </span>
                                    </td>

                                </tr>

                            <%
                                }
                            } %>

                        </tbody>

                    </table>

                </div>

            </section>

        <% } %>

    </div>

    <!-- SEARCH FUNCTION -->

    <script>

        function filterRows() {

            var input = document.getElementById('staffSearch');

            var filter = input.value.toLowerCase();

            var rows = document.querySelectorAll('#reportTable tbody tr');

            rows.forEach(function(row) {

                row.style.display =
                    row.innerText.toLowerCase().includes(filter)
                    ? ''
                    : 'none';

            });

        }

        function toggleMenu() {

            const sidebar = document.getElementById("sidebar");
            const overlay = document.getElementById("mobileOverlay");
            const button = document.getElementById("menuButton");

            sidebar.classList.toggle("active");
            overlay.classList.toggle("active");

            const isOpen = sidebar.classList.contains("active");

            button.setAttribute("aria-expanded", isOpen);
        }

        function closeMenu() {

            const sidebar = document.getElementById("sidebar");
            const overlay = document.getElementById("mobileOverlay");
            const button = document.getElementById("menuButton");

            sidebar.classList.remove("active");
            overlay.classList.remove("active");

            button.setAttribute("aria-expanded", "false");
        }

    </script>

</body>
</html>
