<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Lecture - Profile.aspx.cs" Inherits="Lecture___Students.Lecture___Profile" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - Profile</title>
     <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />
    <style>
        /* Keep all your existing styles */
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
        
        /* Sidebar Styles */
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
            transform: translateX(0);
            transition: transform 0.3s ease !important;
        }
        
        .sidebar.collapsed {
            transform: translateX(-100%) !important;
        }
        
        .brand-container {
            padding: 20px;
            text-align: center;
            background: rgba(0, 0, 0, 0.05);
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .brand-logo {
            max-width: 150px;
            height: auto;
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
            background-color: rgba(255, 255, 255, 0.15);
            margin-bottom: 15px;
            overflow: hidden;
            display: flex;
            justify-content: center;
            align-items: center;
            border: 3px solid rgba(255, 255, 255, 0.3);
            position: relative;
        }
        
        .profile-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            border-radius: 50%;
        }

        /* Default profile icon styles */
        .default-profile-icon {
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.2), rgba(255, 255, 255, 0.1));
            display: flex;
            justify-content: center;
            align-items: center;
            border-radius: 50%;
            position: absolute;
            top: 0;
            left: 0;
        }

        .default-profile-icon i {
            font-size: 35px;
            color: var(--light);
            opacity: 0.8;
        }

        /* Hide default icon when image is present */
        .profile-image.has-image .default-profile-icon {
            display: none;
        }

        /* Show default icon when no image */
        .profile-image:not(.has-image) img {
            display: none;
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
        
        /* Content Area */
        .content {
            flex-grow: 1;
            margin-left: 260px;
            padding: 30px;
            background-color: var(--gray);
            transition: margin-left 0.3s ease !important;
        }
        
        .content.expanded {
            margin-left: 0 !important;
        }
        
        .content-header {
            margin-bottom: 30px;
        }
        
        .content-header h1 {
            color: var(--secondary);
            font-size: 28px;
            margin-bottom: 10px;
            font-weight: 600;
        }
        
        .content-header p {
            color: var(--text-muted);
            font-size: 16px;
        }

        /* Profile Form Styles */
        .profile-container {
            background-color: var(--light);
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
            padding: 25px;
            margin-bottom: 30px;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: var(--secondary);
            font-weight: 500;
        }
        
        .form-control {
            width: 100%;
            padding: 12px 15px;
            border: 1px solid var(--gray-dark);
            border-radius: 5px;
            font-size: 15px;
            color: var(--secondary);
            transition: border-color 0.2s;
            padding-right: 45px; /* Make space for the eye icon */
        }
        
        .form-control:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(64, 224, 208, 0.2);
        }
        
        .profile-pic-container {
            text-align: center;
            margin-bottom: 25px;
        }
        
        .profile-pic {
            width: 150px;
            height: 150px;
            border-radius: 50%;
            border: 3px solid var(--primary);
            object-fit: cover;
            margin-bottom: 15px;
            position: relative;
        }

        /* Main profile picture styles */
        .main-profile-container {
            width: 150px;
            height: 150px;
            border-radius: 50%;
            border: 3px solid var(--primary);
            margin: 0 auto 15px auto;
            overflow: hidden;
            display: flex;
            justify-content: center;
            align-items: center;
            position: relative;
            background-color: rgba(64, 224, 208, 0.1);
        }

        .main-profile-container img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            border-radius: 50%;
        }

        /* Default icon for main profile picture */
        .main-default-icon {
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(64, 224, 208, 0.2), rgba(64, 224, 208, 0.1));
            display: flex;
            justify-content: center;
            align-items: center;
            border-radius: 50%;
            position: absolute;
            top: 0;
            left: 0;
        }

        .main-default-icon i {
            font-size: 60px;
            color: var(--primary);
            opacity: 0.8;
        }

        /* Hide default icon when image is present */
        .main-profile-container.has-image .main-default-icon {
            display: none;
        }

        /* Show default icon when no image */
        .main-profile-container:not(.has-image) img {
            display: none;
        }
        
        /* 🎯 NEW: Profile Picture Actions - Added while preserving existing styles */
        .picture-actions {
            display: flex;
            gap: 10px;
            justify-content: center;
            align-items: center;
            margin: 15px 0;
            flex-wrap: wrap;
        }
        
        .btn-primary {
            background-color: var(--primary);
            color: var(--light);
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            transition: background-color 0.2s;
            font-size: 15px;
        }
        
        .btn-primary:hover {
            background-color: var(--primary-dark);
        }
        
        /* 🎯 NEW: Delete Button Styles */
        .btn-danger {
            background: linear-gradient(135deg, #dc3545, #c82333);
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-size: 15px;
            font-weight: 600;
        }
        
        .btn-danger:hover {
            background: linear-gradient(135deg, #c82333, #dc3545);
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(220, 53, 69, 0.3);
        }
        
        .btn-secondary {
            background-color: var(--gray);
            color: var(--secondary);
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            transition: background-color 0.2s;
            font-size: 15px;
            margin-left: 10px;
        }
        
        .btn-secondary:hover {
            background-color: var(--gray-dark);
        }

        .section-title {
            font-size: 20px;
            color: var(--secondary);
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 1px solid var(--gray);
        }
        
        .alert {
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 5px;
        }
        
        .alert-success {
            background-color: rgba(40, 167, 69, 0.1);
            border: 1px solid rgba(40, 167, 69, 0.2);
            color: #28a745;
        }
        
        .alert-danger {
            background-color: rgba(220, 53, 69, 0.1);
            border: 1px solid rgba(220, 53, 69, 0.2);
            color: #dc3545;
        }
        
        /* Sidebar toggle button */
        .sidebar-toggle {
            display: block;
            position: fixed;
            top: 15px;
            left: 270px;
            z-index: 101;
            background-color: var(--primary);
            color: white;
            border: none;
            border-radius: 5px;
            padding: 8px 12px;
            cursor: pointer;
            box-shadow: 0 2px 5px rgba(0,0,0,0.2);
            transition: left 0.3s ease;
        }

        .sidebar-toggle.moved {
            left: 15px;
        }

        .sidebar-toggle .fa-times {
            display: none;
        }

        .sidebar-toggle.moved .fa-bars {
            display: none;
        }

        .sidebar-toggle.moved .fa-times {
            display: inline-block;
        }

        /* PASSWORD CONTAINER STYLES */
        .password-container {
            position: relative;
            display: inline-block;
            width: 100%;
        }

        .password-toggle {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            cursor: pointer;
            font-size: 16px;
            color: #666;
            padding: 0;
            width: 20px;
            height: 20px;
            z-index: 10;
        }

        .password-toggle:hover {
            color: var(--primary);
        }

        /* Responsive Styles */
        @media (max-width: 768px) {
            .sidebar {
                width: 70px;
                overflow: hidden;
            }
            
            .brand-container, .welcome-text, .username-text, .brand-tagline, .menu-label, .menu-item span {
                display: none;
            }
            
            .profile-section {
                padding: 15px 5px;
            }
            
            .profile-image {
                width: 40px;
                height: 40px;
                margin-bottom: 10px;
            }

            .default-profile-icon i {
                font-size: 20px;
            }
            
            .menu-item {
                padding: 15px 0;
                justify-content: center;
            }
            
            .menu-item i {
                margin-right: 0;
                font-size: 18px;
            }
            
            .btn-logout {
                margin: 15px 10px;
                padding: 10px;
                justify-content: center;
            }
            
            .btn-logout i {
                margin-right: 0;
            }
            
            .content {
                margin-left: 70px;
            }
            
            /* 🎯 NEW: Responsive picture actions */
            .picture-actions {
                flex-direction: column;
                gap: 8px;
            }
        }

        a.menu-item {
            text-decoration: none;
            color: var(--light);
            display: flex;
            align-items: center;
        }

        a.menu-item:hover, a.menu-item:focus, a.menu-item:active {
            text-decoration: none;
            color: var(--light);
        }

        a.menu-item i {
            margin-right: 12px;
            font-size: 16px;
            width: 20px;
            text-align: center;
        }

        a.menu-item span {
            font-size: 15px;
        }

        /* Animation for form elements */
        .form-fade-in {
            animation: fadeIn 0.5s ease-in-out;
        }
        
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .error-message {
            color: #dc3545;
            font-size: 12px;
            margin-top: 5px;
            display: block;
        }

        .is-valid {
            border-color: #28a745 !important;
        }
        
        .is-invalid {
            border-color: #dc3545 !important;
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
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="dashboard-container">
             <button id="sidebarToggle" type="button" class="sidebar-toggle" onclick="toggleSidebar()">
                <i class="fas fa-bars"></i>
                <i class="fas fa-times"></i>
            </button>
          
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
                    <div class="profile-image" id="sidebarProfileImageContainer" runat="server">
                        <!-- Default profile icon - always present -->
                        <div class="default-profile-icon">
                            <i class="fas fa-user"></i>
                        </div>
                        <!-- Profile picture image -->
                        <asp:Image ID="imgSidebarProfile" runat="server" />
                    </div>
                    <div class="welcome-text">Hello,</div>
                    <div class="username-text">
                        <asp:Label ID="lblSidebarUserName" runat="server"></asp:Label>
                    </div>
                </div>
                
                <div class="menu-items">
                    <div class="menu-label">Main Menu</div>
                    <a href="Lecture - Dashboard.aspx" class="menu-item">
                        <i class="fas fa-home"></i>
                        <span>Dashboard</span>
                    </a>
                    <a href="Lecture - Courses.aspx" class="menu-item">
                        <i class="fas fa-book"></i>
                        <span>My Courses</span>
                    </a>
                    <a href="Lecture - CreateQuiz.aspx" class="menu-item">
                        <i class="fas fa-question-circle"></i>
                        <span>Create Quiz</span>
                    </a>
                      <a href="Lecture - Notes.aspx" class="menu-item">
                      <i class="fas fa-sticky-note"></i>
                      <span>My Notes</span>
                  </a>
                    <a href="Lecture - Forum.aspx" class="menu-item">
                        <i class="fas fa-comments"></i>
                        <span>Forum</span>
                    </a>
                    
                    <div class="menu-label">Account</div>
                    <a href="Lecture - Profile.aspx" class="menu-item active">
                        <i class="fas fa-user"></i>
                        <span>Profile</span>
                    </a>
                        
                </div>
                
                <asp:Button ID="btnLogout" runat="server" CssClass="btn-logout" Text="Logout" OnClick="btnLogout_Click" />
            </div>
            
            <!-- Content Area -->
            <div class="content">
                <div class="content-header">
                    <h1>My Profile</h1>
                    <p>Manage your personal information and account settings</p>
                </div>
                
                <!-- Success message -->
                <asp:Panel ID="pnlSuccess" runat="server" CssClass="alert alert-success" Visible="false">
                    <i class="fas fa-check-circle"></i>&nbsp; 
                    <asp:Label ID="lblSuccess" runat="server"></asp:Label>
                </asp:Panel>
                
                <!-- Error message -->
                <asp:Panel ID="pnlError" runat="server" CssClass="alert alert-danger" Visible="false">
                    <i class="fas fa-exclamation-circle"></i>&nbsp; 
                    <asp:Label ID="lblError" runat="server"></asp:Label>
                </asp:Panel>
                
                <div class="profile-container">
                    <!-- Profile Picture - ENHANCED with Default Icon -->
                    <div class="profile-pic-container">
                        <div class="main-profile-container" id="mainProfileImageContainer" runat="server">
                            <!-- Default profile icon - always present -->
                            <div class="main-default-icon">
                                <i class="fas fa-user"></i>
                            </div>
                            <!-- Profile picture image -->
                            <asp:Image ID="imgProfile" runat="server" />
                        </div>
                        
                        <!-- 🎯 Picture Actions with Delete Button -->
                        <div class="picture-actions">
                            <asp:FileUpload ID="fileProfilePicture" runat="server" />
                            <asp:Button ID="btnUploadPicture" runat="server" Text="📁 Upload Picture" 
                                OnClick="btnUploadPicture_Click" CssClass="btn-primary" />
                            <asp:Button ID="btnDeleteProfilePic" runat="server" Text="🗑️ Remove Picture" 
                                OnClick="btnDeleteProfilePic_Click" CssClass="btn-danger"
                                OnClientClick="return confirm('Are you sure you want to remove your profile picture?');" />
                        </div>
                        
                        <small class="text-muted">Maximum file size: 2MB. Supported formats: JPG, PNG</small>
                    </div>
                    
                    <h2 class="section-title">Personal Information</h2>
                    
                    <!-- Basic Information -->
                    <div class="form-group">
                        <label for="txtFullName">Full Name</label>
                        <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label for="txtEmail">Email</label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label for="txtUsername">Username</label>
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" ReadOnly="true"></asp:TextBox>
                        <small class="text-muted">Username cannot be changed</small>
                    </div>
                    <div class="form-group">
                        <label for="txtUserType">User Type</label>
                        <asp:TextBox ID="txtUserType" runat="server" CssClass="form-control" ReadOnly="true"></asp:TextBox>
                        <small class="text-muted">User type cannot be changed</small>
                    </div>
                    <div class="form-group">
                        <label for="txtDateOfBirth">Date of Birth</label>
                        <asp:TextBox ID="txtDateOfBirth" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                    </div>
                    
                    <h2 class="section-title">Change Password</h2>
                    
                    <!-- Password Change with Show/Hide Feature -->
                    <div class="form-group">
                        <label for="txtCurrentPassword">Current Password</label>
                        <div class="password-container">
                            <asp:TextBox ID="txtCurrentPassword" runat="server" CssClass="form-control" TextMode="Password"></asp:TextBox>
                            <button type="button" class="password-toggle" onclick="togglePassword('<%=txtCurrentPassword.ClientID%>')">
                                👁️
                            </button>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label for="txtNewPassword">New Password</label>
                        <div class="password-container">
                            <asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-control" TextMode="Password"></asp:TextBox>
                            <button type="button" class="password-toggle" onclick="togglePassword('<%=txtNewPassword.ClientID%>')">
                                👁️
                            </button>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label for="txtConfirmPassword">Confirm New Password</label>
                        <div class="password-container">
                            <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-control" TextMode="Password"></asp:TextBox>
                            <button type="button" class="password-toggle" onclick="togglePassword('<%=txtConfirmPassword.ClientID%>')">
                                👁️
                            </button>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <asp:Button ID="btnSaveProfile" runat="server" Text="Save Profile" 
                            CssClass="btn-primary" OnClick="btnSaveProfile_Click" />  
                        <asp:Button ID="btnCancel" runat="server" Text="Cancel" 
                            CssClass="btn-secondary" OnClick="btnCancel_Click" />  
                    </div>
                </div>
            </div>
        </div>
    </form>

    <script>
        // Password show/hide functionality
        function togglePassword(fieldId) {
            var passwordField = document.getElementById(fieldId);
            var toggleButton = passwordField.nextElementSibling;

            if (passwordField.type === "password") {
                passwordField.type = "text";
                toggleButton.innerHTML = "🙈";
                toggleButton.title = "Hide password";
            } else {
                passwordField.type = "password";
                toggleButton.innerHTML = "👁️";
                toggleButton.title = "Show password";
            }
        }

        // Sidebar toggle function
        function toggleSidebar() {
            const sidebar = document.querySelector('.sidebar');
            const content = document.querySelector('.content');
            const toggleButton = document.getElementById('sidebarToggle');

            sidebar.classList.toggle('collapsed');
            content.classList.toggle('expanded');
            toggleButton.classList.toggle('moved');
        }

        // Animation for form elements
        document.addEventListener('DOMContentLoaded', function () {
            const formGroups = document.querySelectorAll('.form-group');
            formGroups.forEach((group, index) => {
                setTimeout(() => {
                    group.classList.add('form-fade-in');
                }, 100 * index);
            });
        });
    </script>
</body>
</html>