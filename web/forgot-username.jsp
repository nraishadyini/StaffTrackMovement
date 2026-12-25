
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Forgot Username | StaffTrackMovement</title>

    <style>
        * {
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            margin: 0;
            min-height: 100vh;
            background: linear-gradient(135deg, #702d3b, #592331);
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }

        .card {
            width: 100%;
            max-width: 480px;
            background: white;
            padding: 40px;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(0,0,0,.15);
        }

        h2 {
            color: #702d3b;
            margin-bottom: 10px;
        }

        p {
            color: #777;
            line-height: 1.6;
            font-size: 14px;
        }

        label {
            display: block;
            margin: 25px 0 10px;
            font-weight: bold;
            font-size: 14px;
        }

        input {
            width: 100%;
            padding: 15px;
            border: 1px solid #ddd;
            border-radius: 10px;
            font-size: 14px;
        }

        button {
            width: 100%;
            padding: 15px;
            margin-top: 25px;
            background: #702d3b;
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: bold;
            cursor: pointer;
        }

        button:hover {
            background: #592331;
        }

        .back {
            display: block;
            text-align: center;
            margin-top: 25px;
            color: #702d3b;
            text-decoration: none;
            font-size: 14px;
        }
    </style>
</head>

<body>

<div class="card">

    <h2>Forgot Username?</h2>

  <p>
    Enter your registered email address.
    If your account is associated with this email,
    we will send your username to that address.
</p>

<% if (request.getAttribute("message") != null) { %>
    <p style="background:#f5e9ec; padding:12px; border-radius:8px; color:#702d3b;">
        <%= request.getAttribute("message") %>
    </p>
<% } %>

<form action="forgot-username" method="POST">

        <label for="email">Registered Email Address</label>

        <input
            type="email"
            id="email"
            name="email"
            placeholder="Enter your registered email"
            required>

        <button type="submit">Retrieve Username</button>

    </form>

    <a href="login.jsp" class="back">← Back to Login</a>

</div>

</body>
</html>
