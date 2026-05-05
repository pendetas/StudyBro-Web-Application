<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Lecture - Registration.aspx.cs" Inherits="Lecture___Students.Lecture___Registration" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - Registration</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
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
        body::before {
            content: '';
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(5px);
            -webkit-backdrop-filter: blur(5px);
            z-index: 1;
        }

        /* Alternative overlay blur */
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

        /* MAIN CONTAINER - PROPER SIZE */
        .container {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            -webkit-backdrop-filter: blur(20px);
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 20px;
    
            /* REASONABLE SIZE */
            padding: 40px;
            width: 450px;
            max-height: 90vh;
            overflow-y: auto;
    
            box-shadow: 
                0 20px 40px rgba(0, 0, 0, 0.15),
                0 10px 20px rgba(0, 0, 0, 0.1);
    
            position: relative;
            z-index: 2;
        }

        /* LOGO OUTSIDE THE CONTAINER - LIKE LOGIN PAGE */
        .logo-container {
            text-align: center;
            margin-bottom: 30px;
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
            margin-bottom: 0.5rem;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }

        .logo-text i {
            margin-right: 0.5rem;
            font-size: 2.7rem;
            color: var(--light);
        }

        .tagline {
            text-align: center;
            color: var(--light);
            font-size: 18px;
            font-weight: 300;
            letter-spacing: 1px;
            text-shadow: 1px 1px 2px rgba(0,0,0,0.3);
        }

        /* Header inside form */
        .header {
            text-align: center;
            margin-bottom: 30px;
        }

        .header h2 {
            color: var(--secondary);
            margin: 0;
            font-weight: 600;
            font-size: 24px;
            margin-bottom: 5px;
        }

        .header p {
            color: #666;
            margin-top: 5px;
            font-size: 14px;
        }

        /* Form elements */
        .form-group {
            margin-bottom: 20px;
        }

        .form-label {
            display: block;
            margin-bottom: 6px;
            color: var(--secondary);
            font-size: 14px;
            font-weight: 500;
        }

        .form-control {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            background: rgba(255, 255, 255, 0.9);
            transition: all 0.3s ease;
            box-sizing: border-box;
        }

        .form-control:focus {
            border-color: var(--primary);
            outline: none;
            background: rgba(255, 255, 255, 1);
            box-shadow: 0 0 10px rgba(64, 224, 208, 0.3);
        }

        /* Button styling */
        .btn {
            width: 100%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            border: none;
            border-radius: 8px;
            color: var(--light);
            cursor: pointer;
            font-size: 16px;
            font-weight: 600;
            padding: 12px 15px;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.3s ease;
            margin-top: 10px;
        }

        .btn:hover {
            background: linear-gradient(135deg, var(--primary-dark), #008B8B);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(64, 224, 208, 0.4);
        }

        /* Message styling */
        .message {
            text-align: center;
            margin-top: 15px;
            font-size: 14px;
        }

        .success {
            color: #4CAF50;
        }

        .error {
            color: #f44336;
        }

        /* Login link */
        .login-link {
            text-align: center;
            margin-top: 20px;
            font-size: 14px;
            color: #666;
        }

        .login-link a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s ease;
        }

        .login-link a:hover {
            color: var(--primary-dark);
            text-decoration: underline;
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
                    <h2>Create Account</h2>
                    <p>Join StudyBro to enhance your learning experience</p>
                </div>
            
                <div class="form-group">
                    <label for="fullname" class="form-label">Full Name</label>
                    <asp:TextBox ID="fullname" runat="server" CssClass="form-control" placeholder="Enter your full name"></asp:TextBox>
                </div>
            
                <div class="form-group">
                    <label for="username" class="form-label">Username</label>
                    <asp:TextBox ID="username" runat="server" CssClass="form-control" placeholder="Choose a username"></asp:TextBox>
                </div>
            
                <div class="form-group">
                    <label for="email" class="form-label">Email Address</label>
                    <asp:TextBox ID="email" runat="server" CssClass="form-control" placeholder="Enter your email" TextMode="Email"></asp:TextBox>
                </div>
            
                <div class="form-group">
                    <label for="password" class="form-label">Password</label>
                    <asp:TextBox ID="password" runat="server" CssClass="form-control" placeholder="Create a password" TextMode="Password"></asp:TextBox>
                </div>
            
                <div class="form-group">
                    <label for="userType" class="form-label">Register as: </label>
                    <asp:DropDownList ID="userType" runat="server" CssClass="form-control">
                        <asp:ListItem Text="Select User Type" Value="" Selected="True"></asp:ListItem>
                        <asp:ListItem Text="Student" Value="Student"></asp:ListItem>
                        <asp:ListItem Text="Lecturer" Value="Lecturer"></asp:ListItem>
                    </asp:DropDownList>
                </div>
            
                <div class="form-group">
                    <label for="dateOfBirth" class="form-label">Date of Birth</label>
                    <asp:TextBox ID="dateOfBirth" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                </div>
            
                <div class="form-group">
                    <asp:Button ID="btnRegister" runat="server" Text="Register" CssClass="btn" OnClick="btnRegister_Click" />
                </div>
            
                <div class="message">
                    <asp:Label ID="lblMessage" runat="server"></asp:Label>
                </div>
            
                <div class="login-link">
                    Already have an account? <asp:LinkButton ID="lnkLogin" runat="server" PostBackUrl="~/Lecture - Login.aspx">Login here</asp:LinkButton>
                </div>
            </div>
        </div>
    </form>
</body>
</html>
