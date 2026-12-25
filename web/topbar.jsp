
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String topbarName = (String) session.getAttribute("fullName");
    String topbarRole = (String) session.getAttribute("role");

    if (topbarName == null || topbarName.trim().isEmpty()) {
        topbarName = "User";
    }

    if (topbarRole == null || topbarRole.trim().isEmpty()) {
        topbarRole = "Employee";
    }

    String topbarTitle = (String) request.getAttribute("pageTitle");
    String topbarSubtitle = (String) request.getAttribute("pageSubtitle");

    if (topbarTitle == null) {
        topbarTitle = "StaffTrackMovement";
    }

    if (topbarSubtitle == null) {
        topbarSubtitle = "Workforce Management System";
    }

    String avatarLetter = topbarName.substring(0, 1).toUpperCase();
%>

<header class="topbar">

    <div class="topbar-left">

        <button
            type="button"
            class="menu-toggle"
            id="menuToggle"
            aria-label="Open navigation menu"
            aria-expanded="false">
            ☰
        </button>

        <div class="topbar-heading">
            <h1><%= topbarTitle %></h1>
            <p><%= topbarSubtitle %></p>
        </div>

    </div>

    <div class="topbar-user">

        <div class="topbar-avatar">
            <%= avatarLetter %>
        </div>

        <div class="topbar-user-details">
            <strong><%= topbarName %></strong>
            <span><%= topbarRole %></span>
        </div>

    </div>

</header>
