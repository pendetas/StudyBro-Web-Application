<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Student - Courses.aspx.cs" Inherits="Student.Courses" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - Courses</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />
    <style>
        
        /* Root Variables */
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

        /* Base Styles */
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
            text-decoration: none;
            color: var(--light);
        }

        .menu-item:hover {
            background-color: rgba(255, 255, 255, 0.1);
            border-left-color: var(--light);
            text-decoration: none;
            color: var(--light);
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

        /* Alert styles */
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

        .brand-container {
            padding: 20px 15px;
            text-align: center;
            border-bottom: 1px solid rgba(255,255,255,0.1);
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

        /* Responsive styles */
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
        }
        /* Additional styles for course cards */
        .courses-list {
            margin-top: 20px;
        }

        .course-row {
            background-color: #ffffff;
            padding: 20px;
            margin-bottom: 15px;
            border-radius: 5px;
            border: 1px solid #e9ecef;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .course-info {
            flex-grow: 1;
        }

        .course-title {
            font-size: 18px;
            font-weight: 600;
            color: #333333;
            margin-bottom: 5px;
        }

        .course-instructor {
            font-size: 14px;
            color: #6c757d;
            margin-bottom: 5px;
        }

        .course-description {
            font-size: 14px;
            color: #333333;
            margin-bottom: 0;
        }

        .course-actions {
            margin-left: 20px;
        }

        .btn-continue {
            background-color: #4ECDC4; /* Same tosca as sidebar */
            color: white;
            border: none;
            padding: 12px 24px; /* Slightly larger to match sidebar elements */
            font-size: 14px;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; /* Modern sidebar font */
            font-weight: 500; /* Medium weight like sidebar */
            border-radius: 6px; /* Rounded like sidebar elements */
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }

        .btn-continue:hover {
            background-color: #45B7B8; /* Darker tosca on hover */
        }

        .btn-enroll-simple {
            background-color: #4ECDC4; /* Same tosca as sidebar */
            color: white;
            border: none;
            padding: 12px 24px; /* Slightly larger to match sidebar elements */
            font-size: 14px;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; /* Modern sidebar font */
            font-weight: 500; /* Medium weight like sidebar */
            border-radius: 6px; /* Rounded like sidebar elements */
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }

        .btn-enroll-simple:hover {
            background-color: #45B7B8; /* Darker tosca on hover */
        }
    </style>
    
    <!-- Sidebar toggle script -->
    <script type="text/javascript">
        function toggleSidebar() {
            const sidebar = document.querySelector('.sidebar');
            const content = document.querySelector('.content');
            const toggleButton = document.getElementById('sidebarToggle');

            sidebar.classList.toggle('collapsed');
            content.classList.toggle('expanded');
            toggleButton.classList.toggle('moved');
        }
    </script>
</head>
<body>
    <form id="form1" runat="server">
        <div class="dashboard-container">
            <!-- Sidebar toggle button -->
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
                    <div class="profile-image" id="profileImageContainer" runat="server">
                        <!-- Default profile icon - always present -->
                        <div class="default-profile-icon">
                            <i class="fas fa-user"></i>
                        </div>
                        <!-- Profile picture image -->
                        <asp:Image ID="imgProfilePic" runat="server" />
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
                    <a href="Student - Courses.aspx" class="menu-item active">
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
                    
                </div>
                
                <asp:Button ID="btnLogout" runat="server" CssClass="btn-logout" Text="Logout" OnClick="btnLogout_Click" />
            </div>
            
            <!-- Content Area -->
            <div class="content">
                <div class="content-header">
                    <h1>Available Courses</h1>
                    <p>Browse and enroll in courses to enhance your learning journey</p>
                </div>
                
                <!-- Messages section -->
                <asp:Panel ID="pnlSuccess" runat="server" CssClass="alert alert-success" Visible="false">
                    <i class="fas fa-check-circle"></i>&nbsp; 
                    <asp:Label ID="lblSuccess" runat="server"></asp:Label>
                </asp:Panel>
                
                <asp:Panel ID="pnlError" runat="server" CssClass="alert alert-danger" Visible="false">
                    <i class="fas fa-exclamation-circle"></i>&nbsp; 
                    <asp:Label ID="lblError" runat="server"></asp:Label>
                </asp:Panel>
                
                <!-- Course Listing -->
                <div class="courses-list">
                    <asp:Repeater ID="rptCourses" runat="server" OnItemCommand="rptCourses_ItemCommand">
                        <ItemTemplate>
                            <div class="course-row">
                                <div class="course-info">
                                    <h3 class="course-title"><%# Eval("Title") %></h3>
                                    <p class="course-instructor">Instructor: <%# Eval("InstructorName") %></p>
                                    <p class="course-description"><%# Eval("Description") %></p>
                                </div>
                                <div class="course-actions">
                                    <asp:Button ID="btnEnroll" runat="server" 
                                        Text='<%# Convert.ToBoolean(Eval("IsEnrolled")) ? "Continue Learning" : "Enroll Now" %>' 
                                        CssClass='<%# Convert.ToBoolean(Eval("IsEnrolled")) ? "btn-continue" : "btn-enroll-simple" %>'
                                        CommandName='<%# Convert.ToBoolean(Eval("IsEnrolled")) ? "Continue" : "Enroll" %>'
                                        CommandArgument='<%# Eval("CourseID") %>' />
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>
    </form>
</body>
</html>