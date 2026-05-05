<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Admin - Login.aspx.cs" Inherits="Lecture_Student_Update.Admin___Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>User Login</title>
    <style>
        :root {
            --primary: #40E0D0; 
            --primary-dark: #2fc4b5;
            --secondary: #333333; 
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
        
        body {
            background-color: var(--gray);
            height: 100vh;
            margin: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #40E0D0, #20b2aa);
        }
        
        .logo-container {
            text-align: center;
            margin-bottom: 20px;
        }
        
        .logo {
            max-width: 200px;
            height: auto;
        }
        
        .container {
            background-color: var(--light);
            border-radius: 10px;
            box-shadow: 0 14px 28px rgba(0,0,0,0.1), 0 10px 10px rgba(0,0,0,0.05);
            width: 400px;
            padding: 40px;
            text-align: center;
        }
        
        .header {
            text-align: center;
            margin-bottom: 30px;
        }
        
        .header h2 {
            color: var(--secondary);
            margin: 0;
            font-weight: 600;
        }
        
        .header p {
            color: #777;
            margin-top: 10px;
            font-size: 14px;
        }
        
        .form-group {
            margin-bottom: 20px;
            text-align: left;
        }
        
        .form-control {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 5px;
            box-sizing: border-box;
            font-family: inherit;
            font-size: 14px;
            transition: border-color 0.3s ease;
        }
        
        .form-control:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 0 2px rgba(64, 224, 208, 0.25);
        }
        
        .btn {
            width: 100%;
            background: var(--primary);
            border: none;
            border-radius: 5px;
            color: var(--light);
            cursor: pointer;
            font-size: 16px;
            font-weight: 500;
            padding: 12px;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.3s ease;
            margin-bottom: 15px;
        }
        
        .btn:hover {
            background: var(--primary-dark);
            transform: translateY(-3px);
            box-shadow: 0 5px 10px rgba(0,0,0,0.2);
        }
        
        .btn:disabled {
            background: #ccc;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }
        
        .message {
            text-align: center;
            margin: 15px 0;
            font-size: 14px;
            padding: 10px;
            border-radius: 5px;
        }
        
        .success {
            color: #4CAF50;
            background-color: #f0f8f0;
            border: 1px solid #4CAF50;
        }
        
        .error {
            color: #f44336;
            background-color: #fdf0f0;
            border: 1px solid #f44336;
        }
        
        .info {
            color: #2196F3;
            background-color: #f0f6ff;
            border: 1px solid #2196F3;
        }
        
        .form-label {
            display: block;
            margin-bottom: 6px;
            color: var(--secondary);
            font-size: 14px;
            font-weight: 500;
        }
        
        .login-options {
            margin: 20px 0;
        }
        
        .checkbox-group {
            text-align: left;
            margin: 15px 0;
        }
        
        .checkbox-group input[type="checkbox"] {
            margin-right: 8px;
        }
        
        .checkbox-group label {
            font-size: 14px;
            color: var(--secondary);
            cursor: pointer;
        }
        
        .forgot-password {
            text-align: center;
            margin: 15px 0;
        }
        
        .forgot-password a {
            color: var(--primary);
            text-decoration: none;
            font-size: 14px;
            transition: color 0.3s ease;
        }
        
        .forgot-password a:hover {
            color: var(--primary-dark);
            text-decoration: underline;
        }
        
        .register-link {
            text-align: center;
            margin-top: 20px;
            font-size: 14px;
            color: #777;
            padding-top: 20px;
            border-top: 1px solid #eee;
        }
        
        .register-link a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
            transition: color 0.3s ease;
        }
        
        .register-link a:hover {
            color: var(--primary-dark);
            text-decoration: underline;
        }
        
        .user-info {
            background-color: #f8f9fa;
            padding: 15px;
            border-radius: 5px;
            margin: 15px 0;
            text-align: left;
        }
        
        .user-info h4 {
            color: var(--secondary);
            margin-bottom: 10px;
        }
        
        .user-info p {
            margin: 5px 0;
            font-size: 14px;
            color: #666;
        }

        @media (max-width: 600px) {
            .container {
                width: 95%;
                padding: 20px;
            }
        }
        /*logo*/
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
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="logo-text">
            <i class="fas fa-book-open"></i>
            StudyBro
        </div>
        <div class="tagline">
            Learn Easier, Code Smarter 
        </div>
        <br />
        <div class="container">
            <div class="header">
                <h2>Welcome Back</h2>
                <h2> Admin </h2>
                <p>Sign in to your account</p>
            </div>

            <div class="form-group">
                <label for="txtUsername" class="form-label">Username or Email</label>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Enter your username or email"></asp:TextBox>
            </div>

            <div class="form-group">
                <label for="txtPassword" class="form-label">Password</label>
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control" placeholder="Enter your password"></asp:TextBox>
            </div>

            <div class="checkbox-group">
                <asp:CheckBox ID="chkRememberMe" runat="server" />
                <label for="chkRememberMe">Remember me</label>
            </div>

            <asp:Button ID="btnLogin" runat="server" Text="Sign In" OnClick="btnLogin_Click" CssClass="btn" />

            

            <asp:Literal ID="litMessage" runat="server"></asp:Literal>

            <asp:Panel ID="pnlUserInfo" runat="server" CssClass="user-info" Visible="false">
                <h4>Login Successful!</h4>
                <p><strong>Welcome:</strong> <asp:Label ID="lblWelcomeName" runat="server"></asp:Label></p>
                <p><strong>Role:</strong> <asp:Label ID="lblUserRole" runat="server"></asp:Label></p>
                <p><strong>Email:</strong> <asp:Label ID="lblUserEmail" runat="server"></asp:Label></p>
                <p><strong>Last Login:</strong> <asp:Label ID="lblLastLogin" runat="server"></asp:Label></p>
                <asp:Button ID="btnLogout" runat="server" Text="Logout" OnClick="btnLogout_Click" CssClass="btn" />
            </asp:Panel>

            
        </div>
    </form>
</body>
</html>