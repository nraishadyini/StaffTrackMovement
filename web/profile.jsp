
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String username = (String) request.getAttribute("username");
    String fullName = (String) request.getAttribute("fullName");
    String email = (String) request.getAttribute("email");
    String role = (String) request.getAttribute("role");
    String profilePicture = (String) request.getAttribute("profilePicture");

    if (username == null) username = "";
    if (fullName == null) fullName = "";
    if (email == null) email = "";
    if (role == null) role = "";

    boolean hasPicture = profilePicture != null
            && !profilePicture.trim().isEmpty();

    String initial = fullName.trim().isEmpty()
            ? "?"
            : fullName.trim().substring(0, 1).toUpperCase();

    String displayName = fullName.isEmpty() ? username : fullName;
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>My Profile | StaffTrackMovement</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, sans-serif;
}

body {
    background: #F7F5F4;
    color: #30292A;
}

/* SIDEBAR */

.sidebar {
    width: 250px;
    height: 100vh;
    background: #702D3B;
    position: fixed;
    top: 0;
    left: 0;
    padding: 28px 18px;
    color: white;
}

.sidebar h2 {
    font-size: 23px;
    margin-bottom: 35px;
    padding-left: 10px;
}

.sidebar a {
    display: block;
    padding: 13px 15px;
    color: #F4E9EB;
    text-decoration: none;
    font-size: 14px;
    border-radius: 9px;
    margin-bottom: 7px;
    transition: .2s;
}

.sidebar a:hover,
.sidebar a.active {
    background: rgba(255,255,255,.16);
    color: white;
}

/* MAIN */

.main-content {
    margin-left: 250px;
    padding: 30px 38px;
}

/* TOPBAR */

.topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 28px;
    gap: 15px;
}

.topbar h1 {
    color: #3D3033;
    font-size: 27px;
}

.topbar p {
    font-size: 13px;
    color: #8B7D80;
    margin-top: 6px;
}

.user-info {
    display: flex;
    align-items: center;
    gap: 12px;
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
    font-weight: bold;
}

.user-details strong {
    display: block;
    font-size: 13px;
}

.user-details span {
    font-size: 11px;
    color: #8B7D80;
}

/* PROFILE HERO */

.profile-header {
    background: linear-gradient(115deg, #702D3B, #965765);
    padding: 32px;
    border-radius: 17px;
    color: white;
    display: flex;
    align-items: center;
    gap: 25px;
    margin-bottom: 25px;
    box-shadow: 0 5px 15px rgba(112,45,59,.10);
}

.profile-avatar {
    width: 115px;
    height: 115px;
    min-width: 115px;
    border-radius: 50%;
    border: 4px solid #E8CDB9;
    background: #FAF7F2;
    display: flex;
    align-items: center;
    justify-content: center;
    overflow: hidden;
    color: #702D3B;
    font-size: 38px;
    font-weight: bold;
}

.profile-avatar img {
    width: 100%;
    height: 100%;
    object-fit: cover;
}

.profile-header h2 {
    font-size: 24px;
    margin-bottom: 8px;
}

.profile-header p {
    color: #F1DADC;
    font-size: 13px;
    margin-bottom: 12px;
}

.role-label {
    display: inline-block;
    background: rgba(255,255,255,.15);
    border: 1px solid rgba(255,255,255,.3);
    border-radius: 30px;
    padding: 6px 14px;
    font-size: 11px;
    font-weight: bold;
    text-transform: uppercase;
}

/* CARDS */

.profile-grid {
    display: grid;
    grid-template-columns: 2fr 1fr;
    gap: 22px;
    align-items: start;
}

.content-card {
    background: white;
    border-radius: 15px;
    padding: 27px;
    box-shadow: 0 3px 12px rgba(0,0,0,.035);
}

.content-card h2 {
    font-size: 19px;
    color: #702D3B;
    margin-bottom: 8px;
}

.card-description {
    font-size: 12px;
    color: #95878A;
    margin-bottom: 25px;
    line-height: 1.6;
}

/* FORM */

.form-group {
    margin-bottom: 20px;
}

.form-group label {
    display: block;
    font-size: 13px;
    font-weight: bold;
    margin-bottom: 9px;
    color: #59494D;
}

.form-group input {
    width: 100%;
    height: 46px;
    padding: 0 13px;
    border: 1px solid #E5DEDF;
    border-radius: 9px;
    font-size: 13px;
    outline: none;
}

.form-group input:focus {
    border-color: #702D3B;
}

.form-group input:read-only {
    background: #F5F3F3;
    color: #887B7D;
    cursor: not-allowed;
}

.profile-upload {
    padding: 19px;
    background: #FAF7F2;
    border: 1px dashed #C8A9A1;
    border-radius: 12px;
    margin-top: 8px;
}

.profile-upload label {
    display: block;
    font-size: 13px;
    font-weight: bold;
    color: #702D3B;
    margin-bottom: 12px;
}

.profile-upload input {
    width: 100%;
    font-size: 12px;
}

.upload-note {
    font-size: 11px;
    color: #887B7D;
    margin-top: 10px;
    line-height: 1.5;
}

.profile-actions {
    display: flex;
    gap: 10px;
    margin-top: 22px;
}

.btn {
    border: none;
    border-radius: 9px;
    padding: 13px 20px;
    font-size: 13px;
    font-weight: bold;
    cursor: pointer;
    text-decoration: none;
    display: inline-block;
}

.btn-primary {
    background: #702D3B;
    color: white;
}

.btn-primary:hover {
    background: #57212D;
}

.btn-secondary {
    background: #F0EBEC;
    color: #702D3B;
}

/* ACCOUNT DETAILS */

.account-item {
    padding: 17px 0;
    border-bottom: 1px solid #F0EAEB;
}

.account-item:last-child {
    border-bottom: none;
}

.account-item span {
    display: block;
    color: #998B8E;
    font-size: 11px;
    margin-bottom: 7px;
}

.account-item strong {
    font-size: 14px;
    color: #44383B;
}

/* ALERT */

.alert {
    padding: 14px 17px;
    border-radius: 9px;
    margin-bottom: 20px;
    font-size: 13px;
}

.alert-success {
    background: #E8F5EC;
    color: #287A45;
}

.alert-error {
    background: #FCE9E9;
    color: #B42318;
}

/* RESPONSIVE */

@media(max-width: 1000px) {
    .profile-grid {
        grid-template-columns: 1fr;
    }
}

@media(max-width: 750px) {
    .sidebar {
        width: 200px;
    }

    .main-content {
        margin-left: 200px;
        padding: 22px;
    }
}

@media(max-width: 600px) {
    .sidebar {
        display: none;
    }

    .main-content {
        margin-left: 0;
        padding: 18px;
    }

    .topbar {
        align-items: flex-start;
        flex-direction: column;
    }

    .profile-header {
        flex-direction: column;
        align-items: center;
        text-align: center;
    }

    .content-card {
        padding: 20px;
    }
}
</style>
</head>

<body>

<!-- SIDEBAR -->

<div class="sidebar">

    <h2>StaffTrack</h2>

    <a href="dashboard">Dashboard</a>
    <a href="attendance">Attendance</a>
    <a href="movement">Staff Movement</a>
    <a href="leave">Leave Management</a>

    <% if ("HR".equalsIgnoreCase(role)
        || "MANAGER".equalsIgnoreCase(role)) { %>

        <a href="reports">Attendance Report</a>
        <a href="working-days">Working Day Calculation</a>

    <% } %>

    <a href="profile" class="active">My Profile</a>
    <a href="logout">Logout</a>

</div>

<!-- MAIN CONTENT -->

<div class="main-content">

    <div class="topbar">

        <div>
            <h1>My Profile</h1>
            <p>Manage your personal information and account details.</p>
        </div>

        <div class="user-info">

            <div class="user-avatar">
                <%= initial %>
            </div>

            <div class="user-details">
                <strong><%= displayName %></strong>
                <span><%= role %></span>
            </div>

        </div>

    </div>

    <% if (request.getParameter("message") != null) { %>
        <div class="alert alert-success">
            Profile updated successfully.
        </div>
    <% } %>

    <% if (request.getParameter("error") != null) { %>
        <div class="alert alert-error">
            <%= request.getParameter("error") %>
        </div>
    <% } %>

    <!-- PROFILE HEADER -->

    <section class="profile-header">

        <div class="profile-avatar">

            <% if (hasPicture) { %>
                <img src="profile-image" alt="Profile Picture">
            <% } else { %>
                <%= initial %>
            <% } %>

        </div>

        <div>
            <h2><%= displayName %></h2>
            <p>@<%= username %></p>

            <span class="role-label">
                <%= role %>
            </span>
        </div>

    </section>

    <!-- PROFILE CONTENT -->

    <div class="profile-grid">

        <!-- PERSONAL INFORMATION -->

        <div class="content-card">

            <h2>Personal Information</h2>

            <p class="card-description">
                Update your name, email address and profile picture.
            </p>

            <form action="profile"
                  method="POST"
                  enctype="multipart/form-data">

                <div class="form-group">
                    <label for="username">Username</label>

                    <input type="text"
                           id="username"
                           value="<%= username %>"
                           readonly>
                </div>

                <div class="form-group">
                    <label for="fullName">Full Name</label>

                    <input type="text"
                           id="fullName"
                           name="fullName"
                           value="<%= fullName %>"
                           maxlength="100"
                           required>
                </div>

                <div class="form-group">
                    <label for="email">Email Address</label>

                    <input type="email"
                           id="email"
                           name="email"
                           value="<%= email %>"
                           maxlength="150"
                           required>
                </div>

                <div class="profile-upload">

                    <label for="profilePicture">
                        Change Profile Picture
                    </label>

                    <input type="file"
                           id="profilePicture"
                           name="profilePicture"
                           accept=".jpg,.jpeg,.png,image/jpeg,image/png"
                           onchange="previewImage(event)">

                    <p class="upload-note">
                        Supported formats: JPG, JPEG and PNG.
                        Maximum file size: 5MB.
                    </p>

                    <div id="previewContainer"
                         style="display:none;margin-top:18px">

                        <p style="font-size:12px;font-weight:bold;margin-bottom:10px">
                            Image Preview
                        </p>

                        <img id="imagePreview"
                             alt="New profile picture preview"
                             style="width:100px;height:100px;
                             object-fit:cover;border-radius:50%;
                             border:3px solid #E8CDB9">

                    </div>

                </div>

                <div class="profile-actions">

                    <button type="submit" class="btn btn-primary">
                        Save Changes
                    </button>

                    <a href="profile" class="btn btn-secondary">
                        Cancel
                    </a>

                </div>

            </form>

        </div>

        <!-- ACCOUNT INFORMATION -->

        <div class="content-card">

            <h2>Account Information</h2>

            <p class="card-description">
                Your account details.
            </p>

            <div class="account-item">
                <span>Username</span>
                <strong><%= username %></strong>
            </div>

            <div class="account-item">
                <span>Account Role</span>
                <strong><%= role %></strong>
            </div>

            <div class="account-item">
                <span>Registered Email</span>
                <strong style="word-break:break-word">
                    <%= email %>
                </strong>
            </div>

        </div>

    </div>

</div>

<script>

function previewImage(event) {

    const file = event.target.files[0];

    if (!file) return;

    const allowedTypes = ["image/jpeg", "image/png"];

    if (!allowedTypes.includes(file.type)) {
        alert("Please select a JPG, JPEG or PNG image.");
        event.target.value = "";
        return;
    }

    if (file.size > 5 * 1024 * 1024) {
        alert("Image size must not exceed 5MB.");
        event.target.value = "";
        return;
    }

    const reader = new FileReader();

    reader.onload = function(e) {

        document.getElementById("imagePreview").src =
            e.target.result;

        document.getElementById("previewContainer")
            .style.display = "block";

    };

    reader.readAsDataURL(file);
}

</script>

</body>
</html>
