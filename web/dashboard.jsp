
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String fullName = (String) session.getAttribute("fullName");
    String role = (String) session.getAttribute("role");
    String attendanceStatus = (String) request.getAttribute("attendanceStatus");

    if (fullName == null) {
        fullName = "User";
    }

    if (role == null) {
        role = "EMPLOYEE";
    }

    if (attendanceStatus == null) {
        attendanceStatus = "NOT CLOCKED IN";
    }

    String initial = fullName.substring(0, 1).toUpperCase();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Dashboard | StaffTrackMovement</title>

    <link rel="stylesheet" href="css/style.css">

    <style>
        /* TOPBAR */
        .topbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 18px 25px;
            background: #ffffff;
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

        /* WELCOME CARD */
        .welcome-card {
            margin-bottom: 25px;
        }

        /* DASHBOARD GRID */
        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 20px;
        }

        .dashboard-card {
            min-width: 0;
        }

        .dashboard-card .status {
            font-weight: bold;
            color: #702D3B;
        }

        /* TABLET */
        @media screen and (max-width: 1024px) {
            .dashboard-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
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

            .welcome-card {
                padding: 22px 18px;
                margin-bottom: 20px;
                border-radius: 15px;
            }

            .welcome-card h2 {
                font-size: 21px;
                line-height: 1.4;
            }

            .welcome-card p {
                font-size: 13px;
                line-height: 1.6;
            }

            .dashboard-grid {
                grid-template-columns: 1fr;
                gap: 14px;
            }

            .dashboard-card {
                padding: 20px;
                border-radius: 14px;
            }

            .dashboard-card h3 {
                font-size: 16px;
            }

            .dashboard-card p {
                font-size: 13px;
                line-height: 1.6;
            }

            .card-link {
                display: inline-block;
                padding: 10px 0;
                margin-top: 5px;
            }
        }

        /* SMALL MOBILE */
        @media screen and (max-width: 380px) {
            .main-content {
                padding: 14px;
            }

            .topbar-title h1 {
                font-size: 20px;
            }

            .welcome-card h2 {
                font-size: 19px;
            }

            .dashboard-card {
                padding: 16px;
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
                    <h1>Dashboard</h1>
                    <p>Welcome to StaffTrackMovement</p>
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

        <!-- WELCOME CARD -->
        <div class="welcome-card">

            <h2>Welcome, <%= fullName %>!</h2>

            <p>
                Manage your attendance, movement and leave
                applications here.
            </p>

        </div>

        <!-- DASHBOARD CARDS -->
        <div class="dashboard-grid">

            <!-- ATTENDANCE -->
            <div class="dashboard-card">

                <h3>Attendance Status</h3>

                <p class="status">
                    <%= attendanceStatus %>
                </p>

                <a href="attendance" class="card-link">
                    Manage Attendance
                </a>

            </div>

            <!-- STAFF MOVEMENT -->
            <div class="dashboard-card">

                <h3>Staff Movement</h3>

                <p>
                    Record and monitor staff movement.
                </p>

                <a href="movement" class="card-link">
                    View Movement
                </a>

            </div>

            <!-- LEAVE MANAGEMENT -->
            <div class="dashboard-card">

                <h3>Leave Management</h3>

                <p>
                    Submit and manage leave applications.
                </p>

                <a href="leave" class="card-link">
                    View Leave
                </a>

            </div>

            <!-- WORKING DAY CALCULATION -->
            <div class="dashboard-card">

                <h3>Working Day Calculation</h3>

                <p>
                    Calculate working days between two dates.
                </p>

                <a href="working-days" class="card-link">
                    Calculate Days
                </a>

            </div>

            <!-- ATTENDANCE REPORT -->
            <% if ("HR".equals(role) || "MANAGER".equals(role)) { %>

                <div class="dashboard-card">

                    <h3>Attendance Report</h3>

                    <p>
                        View staff attendance records.
                    </p>

                    <a href="reports" class="card-link">
                        Generate Report
                    </a>

                </div>

            <% } %>

            <!-- MY PROFILE -->
            <div class="dashboard-card">

                <h3>My Profile</h3>

                <p>
                    View and update your profile information.
                </p>

                <a href="profile" class="card-link">
                    View Profile
                </a>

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
