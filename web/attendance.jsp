
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String attendanceStatus = (String) request.getAttribute("attendanceStatus");
    String clockIn = (String) request.getAttribute("clockIn");
    String clockOut = (String) request.getAttribute("clockOut");
    String breakStart = (String) request.getAttribute("breakStart");
    String breakEnd = (String) request.getAttribute("breakEnd");

    if (attendanceStatus == null) attendanceStatus = "Not Clocked In";
    if (clockIn == null) clockIn = "-";
    if (clockOut == null) clockOut = "-";
    if (breakStart == null) breakStart = "-";
    if (breakEnd == null) breakEnd = "-";

    String message = (String) session.getAttribute("attendanceMessage");
    session.removeAttribute("attendanceMessage");

    String fullName = (String) session.getAttribute("fullName");
    String role = (String) session.getAttribute("role");

    if (fullName == null || fullName.trim().isEmpty()) {
        fullName = "User";
    }

    if (role == null || role.trim().isEmpty()) {
        role = "Employee";
    }

    String avatarLetter = fullName.substring(0, 1).toUpperCase();
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Attendance | StaffTrackMovement</title>

    <link rel="stylesheet" href="css/style.css">

    <style>

        /* =================================
           TOPBAR
        ================================= */

        .topbar {
            position: sticky;
            top: 0;
            z-index: 900;
            width: 100%;
            min-height: 82px;
            padding: 15px 25px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            background: rgba(255, 253, 249, 0.97);
            border-bottom: 1px solid #EDE4E1;
            box-sizing: border-box;
            backdrop-filter: blur(12px);
            margin-bottom: 25px;
        }

        .topbar-left {
            display: flex;
            align-items: center;
            gap: 15px;
            min-width: 0;
        }

        .topbar-heading h1 {
            margin: 0;
            color: #442D33;
            font-size: 23px;
            font-weight: 800;
            line-height: 1.3;
        }

        .topbar-heading p {
            margin: 5px 0 0;
            color: #887B7D;
            font-size: 12px;
        }

        .back-link {
            display: inline-block;
            margin-top: 5px;
            color: #702D3B;
            font-size: 12px;
            text-decoration: none;
            font-weight: 600;
        }

        .back-link:hover {
            text-decoration: underline;
        }

        /* USER PROFILE */

        .topbar-user {
            display: flex;
            align-items: center;
            gap: 11px;
            padding: 9px 14px;
            background: #FFFFFF;
            border: 1px solid #EDE4E1;
            border-radius: 14px;
            flex-shrink: 0;
        }

        .topbar-avatar {
            width: 42px;
            height: 42px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            background: #F6D9A6;
            color: #702D3B;
            font-size: 17px;
            font-weight: 800;
        }

        .topbar-user-details {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .topbar-user-details strong {
            color: #442D33;
            font-size: 13px;
        }

        .topbar-user-details span {
            color: #887B7D;
            font-size: 10px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        /* MENU BUTTON */

        .mobile-menu-btn {
            display: none;
            width: 44px;
            height: 44px;
            background: #702D3B;
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 22px;
            cursor: pointer;
            flex-shrink: 0;
        }

        .mobile-overlay {
            display: none;
        }

        /* =================================
           ATTENDANCE CONTENT
        ================================= */

        .attendance-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 15px;
        }

        .attendance-item {
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .action-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 15px;
        }

        .action-grid form {
            width: 100%;
        }

        .action-grid button {
            width: 100%;
            min-height: 45px;
        }

        /* TABLET */

        @media screen and (max-width: 1024px) {

            .attendance-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

            .action-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

        }

        /* =================================
           MOBILE
        ================================= */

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
            }

            .main-content {
                margin-left: 0 !important;
                width: 100% !important;
                padding: 18px !important;
                box-sizing: border-box;
            }

            .topbar {
                margin: -18px -18px 22px;
                width: calc(100% + 36px);
                min-height: 75px;
                padding: 12px 14px;
                gap: 8px;
            }

            .topbar-left {
                gap: 10px;
            }

            .topbar-heading h1 {
                font-size: 17px;
            }

            .topbar-heading p {
                display: none;
            }

            .back-link {
                font-size: 10px;
            }

            .topbar-user {
                padding: 5px;
                gap: 7px;
                border: none;
                background: transparent;
            }

            .topbar-avatar {
                width: 35px;
                height: 35px;
                font-size: 14px;
            }

            .topbar-user-details strong {
                max-width: 105px;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
                font-size: 11px;
            }

            .topbar-user-details span {
                font-size: 9px;
            }

            .content-card {
                padding: 18px;
                margin-bottom: 18px;
                border-radius: 15px;
            }

            .content-card h2 {
                font-size: 18px;
                line-height: 1.4;
            }

            .attendance-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
                gap: 12px;
            }

            .attendance-item {
                padding: 15px;
                border-radius: 12px;
            }

            .attendance-item h3 {
                font-size: 13px;
            }

            .attendance-item p {
                font-size: 14px;
                overflow-wrap: anywhere;
            }

            .action-grid {
                grid-template-columns: 1fr;
                gap: 12px;
            }

            .action-grid button {
                width: 100%;
                min-height: 50px;
                font-size: 14px;
            }

            .alert {
                margin-bottom: 15px;
                overflow-wrap: anywhere;
            }

        }

        /* SMALL MOBILE */

        @media screen and (max-width: 380px) {

            .main-content {
                padding: 14px !important;
            }

            .topbar {
                margin: -14px -14px 20px;
                width: calc(100% + 28px);
                padding: 10px;
            }

            .topbar-heading h1 {
                font-size: 15px;
            }

            .topbar-user-details strong {
                max-width: 75px;
            }

            .attendance-grid {
                grid-template-columns: 1fr;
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
         onclick="closeMenu()">
    </div>


    <!-- SIDEBAR -->

    <div class="sidebar" id="sidebar">

        <h2>StaffTrack</h2>

        <a href="dashboard">Dashboard</a>
        <a href="attendance">Attendance</a>
        <a href="movement">Staff Movement</a>
        <a href="leave">Leave Management</a>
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

                <div class="topbar-heading">

                    <h1>Attendance Management</h1>

                    <p>Manage your daily attendance records.</p>

                    <a href="dashboard" class="back-link">
                        ← Back to Dashboard
                    </a>

                </div>

            </div>


            <!-- USER INFORMATION -->

            <div class="topbar-user">

                <div class="topbar-avatar">
                    <%= avatarLetter %>
                </div>

                <div class="topbar-user-details">

                    <strong><%= fullName %></strong>

                    <span><%= role %></span>

                </div>

            </div>

        </div>


        <!-- MESSAGE -->

        <% if (message != null) { %>

            <div class="alert alert-info">
                <%= message %>
            </div>

        <% } %>


        <!-- TODAY'S ATTENDANCE -->

        <div class="content-card">

            <h2>Today's Attendance</h2>

            <p>
                Current Status:
                <strong><%= attendanceStatus %></strong>
            </p>

            <div class="attendance-grid">

                <div class="attendance-item">

                    <h3>Clock In</h3>

                    <p><%= clockIn %></p>

                </div>


                <div class="attendance-item">

                    <h3>Break Start</h3>

                    <p><%= breakStart %></p>

                </div>


                <div class="attendance-item">

                    <h3>Break End</h3>

                    <p><%= breakEnd %></p>

                </div>


                <div class="attendance-item">

                    <h3>Clock Out</h3>

                    <p><%= clockOut %></p>

                </div>

            </div>

        </div>


        <!-- ATTENDANCE ACTIONS -->

        <div class="content-card">

            <h2>Attendance Actions</h2>

            <div class="action-grid">


                <form action="attendance" method="POST">

                    <input type="hidden"
                           name="action"
                           value="clockIn">

                    <button type="submit" class="btn btn-success">
                        Clock In
                    </button>

                </form>


                <form action="attendance" method="POST">

                    <input type="hidden"
                           name="action"
                           value="startBreak">

                    <button type="submit" class="btn btn-warning">
                        Start Break
                    </button>

                </form>


                <form action="attendance" method="POST">

                    <input type="hidden"
                           name="action"
                           value="endBreak">

                    <button type="submit" class="btn btn-primary">
                        End Break
                    </button>

                </form>


                <form action="attendance" method="POST">

                    <input type="hidden"
                           name="action"
                           value="clockOut">

                    <button type="submit" class="btn btn-danger">
                        Clock Out
                    </button>

                </form>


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


        document.addEventListener("keydown", function(event) {

            if (event.key === "Escape") {
                closeMenu();
            }

        });


        document.querySelectorAll(".sidebar a").forEach(function(link) {

            link.addEventListener("click", closeMenu);

        });

    </script>

</body>
</html>
