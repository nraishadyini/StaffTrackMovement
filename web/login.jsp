
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("userId") != null) {
        response.sendRedirect("dashboard");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | StaffTrackMovement</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, Helvetica, sans-serif;
        }

        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #702d3b, #592331);
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 30px 20px;
        }

        .container {
            width: 100%;
            max-width: 575px;
        }

        .header {
            text-align: center;
            color: white;
            margin-bottom: 35px;
        }

        .header h1 {
            font-size: 42px;
            margin-bottom: 14px;
            letter-spacing: -1px;
        }

        .header p {
            font-size: 14px;
            letter-spacing: 3px;
        }

        .login-card {
            background: white;
            padding: 52px 49px 48px;
            border-radius: 28px;
            box-shadow: 0 15px 40px rgba(0,0,0,0.12);
        }

        .login-card h2 {
            font-size: 30px;
            color: #292929;
            margin-bottom: 13px;
        }

        .subtitle {
            color: #888;
            font-size: 17px;
            margin-bottom: 38px;
        }

        .form-group {
            margin-bottom: 27px;
        }

        label {
            display: block;
            font-size: 14px;
            font-weight: bold;
            color: #51464a;
            margin-bottom: 13px;
        }

        input {
            width: 100%;
            height: 59px;
            padding: 0 17px;
            border: 1px solid #dedede;
            border-radius: 13px;
            font-size: 15px;
            outline: none;
        }

        input:focus {
            border-color: #702d3b;
            box-shadow: 0 0 0 3px rgba(112,45,59,0.08);
        }

        .password-wrapper {
            position: relative;
        }

        .password-wrapper input {
            padding-right: 55px;
        }

        .toggle-password {
            position: absolute;
            right: 17px;
            top: 50%;
            transform: translateY(-50%);
            border: none;
            background: transparent;
            cursor: pointer;
            color: #702d3b;
            font-size: 19px;
        }

        .forgot-links {
            display: flex;
            justify-content: space-between;
            gap: 10px;
            margin-top: -12px;
            margin-bottom: 27px;
        }

        .forgot-links a {
            color: #702d3b;
            font-size: 13px;
            font-weight: bold;
            text-decoration: none;
        }

        .forgot-links a:hover {
            text-decoration: underline;
        }

        .login-btn {
            width: 100%;
            height: 54px;
            border: none;
            border-radius: 13px;
            background: linear-gradient(135deg, #702d3b, #874653);
            color: white;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
        }

        .login-btn:hover {
            opacity: 0.92;
        }

        .error-message {
            background: #fdeaea;
            color: #b42318;
            padding: 12px;
            border-radius: 9px;
            font-size: 14px;
            margin-bottom: 22px;
        }

        footer {
            text-align: center;
            color: white;
            font-size: 14px;
            margin-top: 31px;
        }

        @media (max-width: 600px) {
            .header h1 {
                font-size: 30px;
            }

            .header p {
                font-size: 10px;
                letter-spacing: 2px;
            }

            .login-card {
                padding: 35px 25px;
            }

            .forgot-links {
                flex-direction: column;
                align-items: flex-end;
            }
        }
    </style>
</head>

<body>

<div class="container">

    <div class="header">
        <h1>StaffTrackMovement</h1>
        <p>STAFF ATTENDANCE AND MOVEMENT MANAGEMENT SYSTEM</p>
    </div>

    <div class="login-card">

        <h2>Login</h2>
        <p class="subtitle">Please enter your account details.</p>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error-message">
                <%= request.getAttribute("error") %>
            </div>
        <% } %>

        <form action="login" method="POST">

            <div class="form-group">
                <label for="username">Username</label>
                <input
                    type="text"
                    id="username"
                    name="username"
                    placeholder="Enter your username"
                    required
                    autocomplete="username">
            </div>

            <div class="form-group">
                <label for="password">Password</label>

                <div class="password-wrapper">
                    <input
                        type="password"
                        id="password"
                        name="password"
                        placeholder="Enter your password"
                        required
                        autocomplete="current-password">

                    <button
                        type="button"
                        class="toggle-password"
                        onclick="togglePassword()"
                        aria-label="Show or hide password">
                        <span id="eyeIcon">◎</span>
                    </button>
                </div>
            </div>

            <div class="forgot-links">
                <a href="forgot-username.jsp">Forgot Username?</a>
                <a href="forgot-password.jsp">Forgot Password?</a>
            </div>

            <button type="submit" class="login-btn">
                Login
            </button>

        </form>

    </div>

    <footer>
        © 2026 StaffTrackMovement
    </footer>

</div>

<script>
    function togglePassword() {
        const password = document.getElementById("password");
        const eyeIcon = document.getElementById("eyeIcon");

        if (password.type === "password") {
            password.type = "text";
            eyeIcon.textContent = "◉";
        } else {
            password.type = "password";
            eyeIcon.textContent = "◎";
        }
    }
</script>

</body>
</html>
