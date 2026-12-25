
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,java.util.Map" %>

<%
    List<Map<String, Object>> rows =
        (List<Map<String, Object>>) request.getAttribute("leaveList");

    String role = session.getAttribute("role") == null
        ? "EMPLOYEE"
        : session.getAttribute("role").toString().trim();

    String fullName = (String) session.getAttribute("fullName");

    if (fullName == null || fullName.trim().isEmpty()) {
        fullName = "User";
    }

    boolean isAdmin = "HR".equalsIgnoreCase(role)
                   || "MANAGER".equalsIgnoreCase(role);

    String initial = fullName.substring(0, 1).toUpperCase();

    String message = request.getParameter("message");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Leave Management | StaffTrackMovement</title>

    <link rel="stylesheet" href="css/style.css">

    <style>
        .topbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 18px 25px;
            background: #fff;
            border-radius: 14px;
            margin-bottom: 25px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.05);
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

        .table-container {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 750px;
            border-collapse: collapse;
        }

        .inline-form {
            display: inline-block;
            margin: 3px;
        }

        .inline-form button {
            cursor: pointer;
        }

        .empty-message {
            text-align: center;
            padding: 25px;
            color: #888;
        }

        .status-pending {
            color: #b7791f;
            font-weight: bold;
        }

        .status-approved {
            color: #238636;
            font-weight: bold;
        }

        .status-rejected {
            color: #c0392b;
            font-weight: bold;
        }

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
                background: rgba(0,0,0,0.45);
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

            .content-card {
                padding: 18px;
                margin-bottom: 20px;
                border-radius: 14px;
            }

            .content-card h2 {
                font-size: 18px;
            }

            .form-group input,
            .form-group select,
            .form-group textarea {
                width: 100%;
                box-sizing: border-box;
            }

            .btn {
                max-width: 100%;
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

        <% if (isAdmin) { %>
            <a href="reports">Attendance Report</a>
        <% } %>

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
                    <h1>Leave Management</h1>
                    <p>Apply for leave and manage leave applications.</p>
                </div>

            </div>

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

        <!-- SUCCESS MESSAGE -->
        <% if (message != null) { %>
            <div class="alert alert-info">
                <%= message %>
            </div>
        <% } %>

        <!-- ERROR MESSAGE -->
        <% if (error != null) { %>
            <div class="alert alert-error">
                <%= error %>
            </div>
        <% } %>

        <!-- EMPLOYEE LEAVE APPLICATION FORM -->
        <% if (!isAdmin) { %>

            <div class="content-card">

                <h2>Apply for Leave</h2>

                <form action="leave" method="POST">

                    <input type="hidden"
                           name="action"
                           value="apply">

                    <div class="form-group">

                        <label for="leaveType">Leave Type</label>

                        <select id="leaveType"
                                name="leaveType"
                                required>

                            <option value="">Select Leave Type</option>
                            <option value="Annual Leave">Annual Leave</option>
                            <option value="Medical Leave">Medical Leave</option>
                            <option value="Emergency Leave">Emergency Leave</option>
                            <option value="Unpaid Leave">Unpaid Leave</option>
                            <option value="Other">Other</option>

                        </select>

                    </div>

                    <div class="form-group">

                        <label for="startDate">Start Date</label>

                        <input type="date"
                               id="startDate"
                               name="startDate"
                               required>

                    </div>

                    <div class="form-group">

                        <label for="endDate">End Date</label>

                        <input type="date"
                               id="endDate"
                               name="endDate"
                               required>

                    </div>

                    <div class="form-group">

                        <label for="reason">Reason</label>

                        <textarea id="reason"
                                  name="reason"
                                  rows="4"
                                  placeholder="Enter your reason"
                                  required></textarea>

                    </div>

                    <button type="submit" class="btn btn-primary">
                        Submit Application
                    </button>

                </form>

            </div>

        <% } %>

        <!-- LEAVE APPLICATION RECORDS -->
        <div class="content-card">

            <h2>
                <%= isAdmin
                    ? "Staff Leave Applications"
                    : "My Leave Applications" %>
            </h2>

            <div class="table-container">

                <table>

                    <thead>
                        <tr>

                            <% if (isAdmin) { %>
                                <th>Employee</th>
                            <% } %>

                            <th>Leave Type</th>
                            <th>Start Date</th>
                            <th>End Date</th>
                            <th>Reason</th>
                            <th>Status</th>

                            <% if (isAdmin) { %>
                                <th>Action</th>
                            <% } %>

                        </tr>
                    </thead>

                    <tbody>

                        <% if (rows != null && !rows.isEmpty()) {

                            for (Map<String, Object> row : rows) {

                                String status =
                                    String.valueOf(row.get("status"));
                        %>

                            <tr>

                                <% if (isAdmin) { %>
                                    <td>
                                        <%= row.get("full_name") %>
                                    </td>
                                <% } %>

                                <td>
                                    <%= row.get("leave_type") %>
                                </td>

                                <td>
                                    <%= row.get("start_date") %>
                                </td>

                                <td>
                                    <%= row.get("end_date") %>
                                </td>

                                <td>
                                    <%= row.get("reason") %>
                                </td>

                                <td>

                                    <% if ("PENDING".equals(status)) { %>
                                        <span class="status-pending">
                                            PENDING
                                        </span>

                                    <% } else if ("APPROVED".equals(status)) { %>
                                        <span class="status-approved">
                                            APPROVED
                                        </span>

                                    <% } else if ("REJECTED".equals(status)) { %>
                                        <span class="status-rejected">
                                            REJECTED
                                        </span>

                                    <% } else { %>
                                        <%= status %>
                                    <% } %>

                                </td>

                                <% if (isAdmin) { %>

                                    <td>

                                        <% if ("PENDING".equals(status)) { %>

                                            <!-- APPROVE FORM -->
                                            <form action="leave"
                                                  method="POST"
                                                  class="inline-form">

                                                <input type="hidden"
                                                       name="leaveId"
                                                       value="<%= row.get("leave_id") %>">

                                                <input type="hidden"
                                                       name="action"
                                                       value="approve">

                                                <button type="submit"
                                                        class="btn btn-success btn-small">
                                                    Approve
                                                </button>

                                            </form>

                                            <!-- REJECT FORM -->
                                            <form action="leave"
                                                  method="POST"
                                                  class="inline-form">

                                                <input type="hidden"
                                                       name="leaveId"
                                                       value="<%= row.get("leave_id") %>">

                                                <input type="hidden"
                                                       name="action"
                                                       value="reject">

                                                <button type="submit"
                                                        class="btn btn-danger btn-small">
                                                    Reject
                                                </button>

                                            </form>

                                        <% } else { %>

                                            Reviewed

                                        <% } %>

                                    </td>

                                <% } %>

                            </tr>

                        <%
                            }

                        } else {
                        %>

                            <tr>
                                <td colspan="<%= isAdmin ? 7 : 5 %>"
                                    class="empty-message">
                                    No leave applications found.
                                </td>
                            </tr>

                        <% } %>

                    </tbody>

                </table>

            </div>

        </div>

    </div>

    <!-- MOBILE MENU SCRIPT -->
    <script>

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
