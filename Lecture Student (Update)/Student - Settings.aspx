<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Student - Settings.aspx.cs" Inherits="Student.Settings" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - Settings</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />
    <style>
        :root {
            --primary: #40E0D0; /* Turquoise/Tosca blue */
            --primary-dark: #2fc4b5;
            --primary-light: #a0f0ea;
            --secondary: #333333; /* Dark gray for text */
            --light: #ffffff;
            --gray: #f8f9fa;
            --gray-dark: #e9ecef;
            --text-muted: #6c757d;
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        body {
            background-color: var(--gray);
            min-height: 100vh;
            margin: 0;
        }
        
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }
        
        /* Sidebar Styles - STANDARDIZED */
        .sidebar {
            width: 260px;
            background: linear-gradient(180deg, #40E0D0 0%, #20b2aa 100%);
            color: var(--light);
            min-height: 100vh;
            padding: 0;
            display: flex;
            flex-direction: column;
            box-shadow: 3px 0 10px rgba(0,0,0,0.1);
            position: fixed;
            left: 0;
            top: 0;
            bottom: 0;
            z-index: 100;
        }
        
        .brand-container {
            padding: 20px;
            text-align: center;
            background: rgba(0, 0, 0, 0.05);
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .logo-text {
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--light);
            margin-bottom: 10px;
        }

        .logo-text i {
            margin-right: 0.5rem;
            font-size: 1.7rem;
        }
        
        .brand-tagline {
            font-size: 14px;
            margin-top: 5px;
            opacity: 0.9;
        }
        
        .profile-section {
            display: flex;
            flex-direction: column;
            align-items: center;
            padding: 20px 15px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .profile-image {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            background-color: var(--light);
            margin-bottom: 15px;
            overflow: hidden;
            display: flex;
            justify-content: center;
            align-items: center;
            border: 3px solid rgba(255, 255, 255, 0.3);
        }
        
        .profile-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .welcome-text {
            font-size: 14px;
            opacity: 0.9;
            margin-bottom: 5px;
        }
        
        .username-text {
            font-size: 18px;
            font-weight: 600;
        }
        
        .menu-items {
            padding: 15px 0;
            flex-grow: 1;
            overflow-y: auto;
        }
        
        .menu-label {
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: 1px;
            padding: 10px 20px;
            opacity: 0.7;
        }
        
        .menu-item {
            padding: 12px 20px;
            cursor: pointer;
            transition: all 0.2s;
            display: flex;
            align-items: center;
            border-left: 4px solid transparent;
        }
        
        .menu-item:hover {
            background-color: rgba(255, 255, 255, 0.1);
            border-left-color: var(--light);
        }
        
        .menu-item.active {
            background-color: rgba(255, 255, 255, 0.2);
            border-left-color: var(--light);
        }
        
        .menu-item i {
            margin-right: 12px;
            font-size: 16px;
            width: 20px;
            text-align: center;
        }
        
        .menu-item span {
            font-size: 15px;
        }
        
        .btn-logout {
            margin: 15px 20px;
            padding: 12px;
            background-color: rgba(0, 0, 0, 0.1);
            border: none;
            border-radius: 5px;
            color: var(--light);
            font-size: 15px;
            cursor: pointer;
            transition: all 0.2s;
            text-align: left;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .btn-logout:hover {
            background-color: rgba(0, 0, 0, 0.2);
        }
        
        .btn-logout i {
            margin-right: 10px;
        }
        
        /* Link styling for menu items */
        a.menu-item {
            text-decoration: none;
            color: var(--light);
        }

        a.menu-item:hover, a.menu-item:focus {
            text-decoration: none;
            color: var(--light);
        }

        .sidebar a {
            text-decoration: none;
            color: inherit;
        }
        
        /* Content Area */
        .content {
            flex-grow: 1;
            margin-left: 260px;
            padding: 30px;
            background-color: var(--gray);
        }
        
        .content-header {
            margin-bottom: 30px;
        }
        
        .content-header h1 {
            color: var(--secondary);
            font-size: 28px;
            margin-bottom: 10px;
            font-weight: 600;
            display: flex;
            align-items: center;
        }
        
        .content-header h1 i {
            margin-right: 15px;
            color: var(--primary);
        }
        
        .content-header p {
            color: var(--text-muted);
            font-size: 16px;
        }

        /* Settings Sections */
        .settings-section {
            background: var(--light);
            padding: 25px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }

        .section-title {
            color: var(--secondary);
            font-size: 20px;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid var(--gray);
            display: flex;
            align-items: center;
        }

        .section-title i {
            margin-right: 10px;
            color: var(--primary);
        }

        .btn {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            border: none;
            border-radius: 8px;
            color: var(--light);
            cursor: pointer;
            font-size: 16px;
            font-weight: 600;
            padding: 12px 25px;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.3s ease;
            margin-right: 10px;
            text-decoration: none;
            display: inline-block;
        }

        .btn:hover {
            background: linear-gradient(135deg, var(--primary-dark), #008B8B);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(64, 224, 208, 0.4);
        }

        .alert-message {
            padding: 15px 20px;
            margin: 20px 0;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            text-align: center;
        }

        .alert-success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .alert-error {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }

         #btnDeactivate {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            border: none;
            border-radius: 8px;
            color: var(--light);
            cursor: pointer;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            font-size: 15px;
            font-weight: 600;
            padding: 12px 25px;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.3s ease;
            margin-right: 10px;
            text-decoration: none;
            display: inline-block;
        }

        #btnDeactivate:hover {
            background: linear-gradient(135deg, var(--primary-dark), #008B8B);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(64, 224, 208, 0.4);
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="dashboard-container">
            <!-- Sidebar -->
            <div class="sidebar">
                <div class="brand-container">
                    <div class="logo-text">
                        <i class="fas fa-book-open"></i>
                        StudyBro
                    </div>
                    <div class="brand-tagline">Learn Easier, Code Smarter</div>
                </div>
                
                <div class="profile-section">
                    <div class="profile-image">
                       <asp:Image ID="imgProfilePic" runat="server" ImageUrl="https://via.placeholder.com/150" />
                    </div>
                    <div class="welcome-text">Hello,</div>
                    <div class="username-text">
                        <asp:Label ID="lblUserName" runat="server"></asp:Label>
                    </div>
                </div>
                
                <div class="menu-items">
                    <div class="menu-label">Main Menu</div>
                    <a href="Student - Dashboard.aspx" class="menu-item">
                        <i class="fas fa-home"></i>
                        <span>Dashboard</span>
                    </a>
                    <a href="Student - Courses.aspx" class="menu-item">
                        <i class="fas fa-book"></i>
                        <span>Courses</span>
                    </a>
                    <a href="Student - PersonalNotes.aspx" class="menu-item">
                        <i class="fas fa-sticky-note"></i>
                        <span>My Notes</span>
                    </a>

                    
                      <a href="Student - QuizBadge.aspx" class="menu-item">
                      <i class="fas fa-trophy"></i>
                      <span>Quiz Badges</span>

                    </a>
                    <a href="Student - Forum.aspx" class="menu-item">
                        <i class="fas fa-comments"></i>
                        <span>Forum</span>
                    </a>
                    
                    <div class="menu-label">Account</div>
                    <a href="Student - Profile.aspx" class="menu-item">
                        <i class="fas fa-user"></i>
                        <span>Profile</span>
                    </a>
                    <a href="Student - Settings.aspx" class="menu-item active">
                        <i class="fas fa-cog"></i>
                        <span>Settings</span>
                    </a>
                </div>
                
                <asp:Button ID="btnLogout" runat="server" CssClass="btn-logout" Text="Logout" OnClick="btnLogout_Click" />
            </div>
            
            <!-- Content Area -->
            <div class="content">
                <!-- Alert Message -->
                <asp:Label ID="lblMessage" runat="server" Visible="false" CssClass="alert-message"></asp:Label>
                
                <div class="content-header">
                    <h1><i class="fas fa-cog"></i> Account Settings</h1>
                    <p>Manage your account preferences and personal information</p>
                </div>
                
                <!-- Account Management Section -->
                <div class="settings-section">
                    <h2 class="section-title">
                        <i class="fas fa-user-cog"></i> Account Management
                    </h2>
                    
                    <div style="padding: 20px; background: rgba(64, 224, 208, 0.05); border-radius: 8px; margin-bottom: 30px;">
                        <h4 style="margin-bottom: 10px; color: var(--secondary);">
                            <i class="fas fa-info-circle" style="margin-right: 8px; color: var(--primary);"></i>
                            Current Account Status
                        </h4>
                        <p style="color: var(--text-muted); margin: 0; font-size: 14px;">
                            Your account is currently <strong style="color: var(--primary);">Active</strong>. 
                            You have full access to all StudyBro features including courses, notes, and forum discussions.
                        </p>
                    </div>

                    <div style="border: 2px solid #dc3545; border-radius: 8px; padding: 25px; background: #fff5f5;">
                        <h4 style="color: #dc3545; margin-bottom: 15px; display: flex; align-items: center;">
                            <i class="fas fa-exclamation-triangle" style="margin-right: 10px;"></i>
                            Danger Zone
                        </h4>
                       <p style="color: var(--text-muted); margin-bottom: 20px; line-height: 1.5;">
                        Deleting your account will permanently remove all your data from StudyBro.
                        This includes your profile, personal notes, and course progress.
                    </p>

                    <div style="background: rgba(220, 53, 69, 0.1); padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                        <p style="margin: 0; font-size: 13px; color: #721c24;">
                            <strong>Warning:</strong> This action is permanent and cannot be undone. Your account will be completely removed.
                        </p>
                    </div>

                    <asp:Button ID="btnDeactivate" runat="server" Text="Delete My Account" 
                               OnClientClick="return confirm('Are you sure you want to permanently delete your account? This cannot be undone!');" />
                    </div>
                </div>
            </div>
        </div>
    </form>
</body>
</html>