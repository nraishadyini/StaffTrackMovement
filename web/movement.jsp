
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,java.util.Map" %>

<%
    List<Map<String, Object>> rows =
        (List<Map<String, Object>>) request.getAttribute("rows");

    String message = (String) request.getAttribute("message");
    String error = (String) request.getAttribute("error");

    String fullName = (String) session.getAttribute("fullName");
    String role = (String) session.getAttribute("role");

    if (fullName == null) {
        fullName = "User";
    }

    if (role == null) {
        role = "EMPLOYEE";
    }

    String initial = fullName.substring(0, 1).toUpperCase();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Staff Movement | StaffTrackMovement</title>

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

        /* CONTENT */
        .content-card {
            margin-bottom: 25px;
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

        .empty-message {
            text-align: center;
            padding: 25px;
            color: #888;
        }

        /* MOBILE */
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

            .content-card {
                padding: 18px;
                border-radius: 14px;
            }

            .content-card h2 {
                font-size: 18px;
            }

            .form-group input,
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

        <% if ("HR".equals(role) || "MANAGER".equals(role)) { %>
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
                    <h1>Staff Movement</h1>
                    <p>Record and monitor staff movements.</p>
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

        <!-- RECORD NEW MOVEMENT -->
        <div class="content-card">

            <h2>Record New Movement</h2>

            <form action="movement" method="POST">

                <input type="hidden"
                       name="action"
                       value="submit">

                <div class="form-group">
                    <label for="destination">
                        Destination
                    </label>

                    <input type="text"
                           id="destination"
                           name="destination"
                           placeholder="Enter destination"
                           required>
                </div>

                <div class="form-group">
                    <label for="purpose">
                        Purpose of Movement
                    </label>

                    <textarea id="purpose"
                              name="purpose"
                              rows="4"
                              placeholder="Enter purpose"
                              required></textarea>
                </div>

                <div class="form-group">
                    <label for="expectedReturn">
                        Expected Return Date and Time
                    </label>

                    <input type="datetime-local"
                           id="expectedReturn"
                           name="expectedReturn"
                           required>
                </div>

                <button type="submit" class="btn btn-primary">
                    Submit Movement
                </button>

            </form>

        </div>

        <!-- MOVEMENT RECORDS -->
        <div class="content-card">

            <h2>My Movement Records</h2>

            <div class="table-container">

                <table>

                    <thead>
                        <tr>
                            <th>Destination</th>
                            <th>Purpose</th>
                            <th>Departure Time</th>
                            <th>Expected Return</th>
                            <th>Actual Return</th>
                            <th>Action</th>
                        </tr>
                    </thead>

                    <tbody>

                        <% if (rows != null && !rows.isEmpty()) {
                            for (Map<String, Object> row : rows) {
                        %>

                            <tr>

                                <td>
                                    <%= row.get("destination") %>
                                </td>

                                <td>
                                    <%= row.get("purpose") %>
                                </td>

                                <td>
                                    <%= row.get("departure_time") %>
                                </td>

                                <td>
                                    <%= row.get("expected_return") %>
                                </td>

                                <td>
                                    <%= row.get("actual_return") == null
                                        ? "Not Returned"
                                        : row.get("actual_return") %>
                                </td>

                                <td>

                                    <% if (row.get("actual_return") == null) { %>

                                        <form action="movement"
                                              method="POST">

                                            <input type="hidden"
                                                   name="action"
                                                   value="return">

                                            <input type="hidden"
                                                   name="id"
                                                   value="<%= row.get("movement_id") %>">

                                            <button type="submit"
                                                    class="btn btn-success btn-small">
                                                Record Return
                                            </button>

                                        </form>

                                    <% } else { %>

                                        Completed

                                    <% } %>

                                </td>

                            </tr>

                        <%
                            }
                        } else {
                        %>

                            <tr>
                                <td colspan="6" class="empty-message">
                                    No movement records found.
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
