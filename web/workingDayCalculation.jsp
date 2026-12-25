
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>

<%!
    private String escapeHtml(Object value) {
        if (value == null) {
            return "";
        }

        return String.valueOf(value)
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#x27;");
    }
%>

<%
    String role = (String) session.getAttribute("role");
    String fullName = (String) session.getAttribute("fullName");

    String message = request.getParameter("message");
    String error = request.getParameter("error");

    List<Map<String, Object>> records =
        (List<Map<String, Object>>) request.getAttribute("records");

    if (fullName == null) {
        fullName = "User";
    }

    if (records == null) {
        records = java.util.Collections.emptyList();
    }

    boolean canCalculate =
        "HR".equalsIgnoreCase(role) ||
        "MANAGER".equalsIgnoreCase(role);
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Working Day Calculation | StaffTrackMovement</title>

    <link rel="stylesheet" href="css/style.css">

    <style>

        .calculation-note {
            color: #666;
            font-size: 14px;
            line-height: 1.6;
            margin: 8px 0 20px;
        }

        .date-form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
        }

        .history-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }

        .history-heading h2 {
            margin: 0;
        }

        .table-container {
            overflow-x: auto;
            width: 100%;
        }

        .table-container table {
            width: 100%;
            min-width: 680px;
            border-collapse: collapse;
        }

        .result-count {
            color: #666;
            font-size: 13px;
        }

        .empty-state {
            text-align: center;
            padding: 28px 16px;
            color: #777;
        }

        @media (max-width: 768px) {

            .date-form-grid {
                grid-template-columns: 1fr;
                gap: 0;
            }

        }

    </style>
</head>

<body>

    <div class="sidebar">

        <h2>StaffTrack</h2>

        <a href="dashboard">Dashboard</a>
        <a href="attendance">Attendance</a>
        <a href="movement">Staff Movement</a>
        <a href="leave">Leave Management</a>

        <% if (canCalculate) { %>
            <a href="working-days" class="active">
                Working Day Calculation
            </a>
        <% } %>

        <a href="profile">My Profile</a>
        <a href="logout">Logout</a>

    </div>

    <main class="main-content">

        <div class="topbar">

            <div>
                <h1>Working Day Calculation</h1>

                <p>
                    Calculate the number of working days
                    within a selected period.
                </p>
            </div>

            <a href="dashboard" class="back-link">
                Back to Dashboard
            </a>

        </div>

        <% if (message != null && !message.trim().isEmpty()) { %>

            <div class="alert alert-success">
                <%= escapeHtml(message) %>
            </div>

        <% } %>

        <% if (error != null && !error.trim().isEmpty()) { %>

            <div class="alert alert-error">
                <%= escapeHtml(error) %>
            </div>

        <% } %>

        <% if (canCalculate) { %>

            <section class="content-card">

                <h2>Calculate Working Days</h2>

                <p class="calculation-note">
                    Select a start date and an end date.
                    Monday to Friday are counted as working days.
                    Saturday and Sunday are excluded.
                </p>

                <form action="<%= request.getContextPath() %>/working-days"
                      method="post">

                    <div class="date-form-grid">

                        <div class="form-group">

                            <label for="startDate">
                                Start Date
                            </label>

                            <input
                                type="date"
                                id="startDate"
                                name="startDate"
                                required>

                        </div>

                        <div class="form-group">

                            <label for="endDate">
                                End Date
                            </label>

                            <input
                                type="date"
                                id="endDate"
                                name="endDate"
                                required>

                        </div>

                    </div>

                    <button type="submit" class="btn btn-primary">
                        Calculate Working Days
                    </button>

                </form>

            </section>

            <section class="content-card">

                <div class="history-heading">

                    <h2>Calculation History</h2>

                    <span class="result-count">
                        <%= records.size() %> record(s)
                    </span>

                </div>

                <% if (records.isEmpty()) { %>

                    <div class="empty-state">

                        <p>
                            No working-day calculations
                            have been recorded yet.
                        </p>

                    </div>

                <% } else { %>

                    <div class="table-container">

                        <table>

                            <thead>

                                <tr>
                                    <th>No.</th>
                                    <th>Calculated By</th>
                                    <th>Start Date</th>
                                    <th>End Date</th>
                                    <th>Total Working Days</th>
                                    <th>Calculated At</th>
                                </tr>

                            </thead>

                            <tbody>

                                <% int rowNumber = 1; %>

                                <% for (Map<String, Object> record : records) { %>

                                    <tr>

                                        <td>
                                            <%= rowNumber++ %>
                                        </td>

                                        <td>
                                            <%= escapeHtml(record.get("full_name")) %>
                                        </td>

                                        <td>
                                            <%= escapeHtml(record.get("start_date")) %>
                                        </td>

                                        <td>
                                            <%= escapeHtml(record.get("end_date")) %>
                                        </td>

                                        <td>
                                            <strong>
                                                <%= escapeHtml(record.get("total_working_days")) %>
                                            </strong>
                                        </td>

                                        <td>
                                            <%= escapeHtml(record.get("calculated_at")) %>
                                        </td>

                                    </tr>

                                <% } %>

                            </tbody>

                        </table>

                    </div>

                <% } %>

            </section>

        <% } else { %>

            <section class="content-card">

                <h2>Access Restricted</h2>

                <p>
                    Only HR Personnel and Managers can access
                    working-day calculations.
                </p>

            </section>

        <% } %>

    </main>

</body>
</html>

