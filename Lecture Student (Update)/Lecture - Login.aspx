<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Lecture - Login.aspx.cs" Inherits="Lecture___Students.Lecture___Login" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - Login</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css"/>
    <style>
        :root {
            --primary: #40E0D0; /* Turquoise/Tosca blue */
            --primary-dark: #2fc4b5;
            --secondary: #333333; /* Dark gray for text */
            --light: #ffffff;
            --gray: #f8f9fa;
            --gray-dark: #e9ecef;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        html, body {
            height: 100%;
            width: 100%;
        }

        body {
            background: linear-gradient(135deg, #40E0D0, #20B2AA, #008B8B);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            position: relative;
            padding: 20px;
        }

        /* Background blur overlay */

        /* Method 2: Alternative overlay blur */
        body::after {
            content: '';
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.1);
            z-index: 1;
        }

        /* Logo section at top */
        .logo-container {
            text-align: center;
            margin-bottom: 40px;
            position: relative;
            z-index: 3;
        }

        .logo-text {
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--light);
            margin-bottom: 1rem;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }

        .logo-text i {
            margin-right: 0.5rem;
            font-size: 2.7rem;
        }

        .tagline {
            text-align: center;
            color: var(--light);
            font-size: 20px;
            font-weight: 300;
            letter-spacing: 1px;
            text-shadow: 1px 1px 2px rgba(0,0,0,0.3);
        }

        /* LARGER LOGIN CONTAINER */
        .login-form, .container {
            background: rgba(255, 255, 255, 0.95);
            /* Fallback for browsers that don't support backdrop-filter */
            background: linear-gradient(135deg, 
                rgba(255, 255, 255, 0.9), 
                rgba(255, 255, 255, 0.8));
    
            backdrop-filter: blur(20px);
            -webkit-backdrop-filter: blur(20px);
    
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 25px;
    
            /* MAKE IT LARGER */
            padding: 50px 40px;
            width: 100%;
            max-width: 500px; /* Increased from 400px */
            min-width: 450px; /* Added minimum width */
            min-height: 600px; /* Added minimum height */
    
            box-shadow: 
                0 25px 50px rgba(0, 0, 0, 0.15),
                0 10px 20px rgba(0, 0, 0, 0.1),
                inset 0 1px 0 rgba(255, 255, 255, 0.6);
    
            position: relative;
            z-index: 2;
        }

        /* Header inside form */
        .header {
            text-align: center;
            margin-bottom: 40px;
        }

        .header h2 {
            color: var(--secondary);
            margin: 0;
            font-weight: 600;
            font-size: 28px; /* Larger heading */
            margin-bottom: 10px;
        }

        .header p {
            color: #666;
            margin-top: 10px;
            font-size: 16px; /* Larger text */
        }

        /* Form elements - LARGER */
        .form-group {
            margin-bottom: 25px; /* More spacing */
        }

        .form-label {
            display: block;
            margin-bottom: 8px;
            color: var(--secondary);
            font-size: 15px; /* Slightly larger */
            font-weight: 500;
        }

        .form-control {
            width: 100%;
            padding: 18px 15px; /* Larger padding */
            border: 2px solid #e0e0e0;
            border-radius: 12px;
            font-size: 16px;
            background: rgba(255, 255, 255, 0.9);
            transition: all 0.3s ease;
            box-sizing: border-box;
            min-height: 55px; /* Ensure minimum height */
        }

        .form-control:focus {
            border-color: var(--primary);
            outline: none;
            background: rgba(255, 255, 255, 1);
            box-shadow: 0 0 15px rgba(64, 224, 208, 0.3);
            transform: translateY(-1px);
        }

        /* Button styling - LARGER */
        .btn {
            width: 100%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            border: none;
            border-radius: 12px;
            color: var(--light);
            cursor: pointer;
            font-size: 18px; /* Larger font */
            font-weight: 600;
            padding: 18px 15px; /* Larger padding */
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.3s ease;
            margin-top: 15px;
            min-height: 55px; /* Match input height */
        }

        .btn:hover {
            background: linear-gradient(135deg, var(--primary-dark), #008B8B);
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(64, 224, 208, 0.4);
        }

        /* Message styling */
        .message {
            text-align: center;
            margin-top: 25px;
            font-size: 15px;
            padding: 15px;
            border-radius: 8px;
            font-weight: 500;
        }

        .success {
            color: #4CAF50;
            background: rgba(76, 175, 80, 0.15);
            border: 1px solid rgba(76, 175, 80, 0.3);
        }

        .error {
            color: #f44336;
            background: rgba(244, 67, 54, 0.15);
            border: 1px solid rgba(244, 67, 54, 0.3);
        }

        /* Register link */
        .register-link {
            text-align: center;
            margin-top: 30px;
            font-size: 15px;
            color: #666;
        }

        .register-link a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s ease;
        }

        .register-link a:hover {
            color: var(--primary-dark);
            text-decoration: underline;
        }

        /* Remember me section - REMOVED */
        .remember-me {
            display: none !important;
        }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <div>
        <div class="logo-container">
            <div class="logo-text">
                <i class="fas fa-book-open"></i>
                StudyBro
            </div>
            <div class="tagline">Learn Easier, Code Smarter</div>
        </div>
        
        <div class="container">
            <div class="header">
                <h2>Welcome Back</h2>
                <h2>Lecture</h2>
                <p>Sign in to continue to StudyBro</p>
            </div>
            
            <div class="form-group">
                <label for="username" class="form-label">Username</label>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Enter your username"></asp:TextBox>
            </div>
            
            <div class="form-group">
                <label for="password" class="form-label">Password</label>
                <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" placeholder="Enter your password" TextMode="Password"></asp:TextBox>
            </div>
            
            
            <div class="form-group">
                <asp:Button ID="btnLogin" runat="server" Text="Login" CssClass="btn" OnClick="btnLogin_Click" />
            </div>
            
            <div class="message">
                <asp:Label ID="lblMessage" runat="server"></asp:Label>
            </div>
            
            
        </div>
    </div>
</form> 
</body>
</html>
