<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Lecture - Dashboard.aspx.cs" Inherits="Lecture___Students.Lecture___Dashboard" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - Dashboard</title>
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
        
        .stats-cards {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .stat-card {
            background-color: var(--light);
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
            display: flex;
            align-items: center;
        }
        
        .stat-card .icon {
            width: 50px;
            height: 50px;
            background-color: rgba(64, 224, 208, 0.2);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 15px;
        }
        
        .stat-card .icon i {
            color: var(--primary);
            font-size: 20px;
        }
        
        .stat-card .stat-content h3 {
            font-size: 22px;
            color: var(--secondary);
            margin-bottom: 5px;
        }
        
        .stat-card .stat-content p {
            color: var(--text-muted);
            font-size: 14px;
            margin: 0;
        }
        
        .dashboard-cards {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .dashboard-card {
            background-color: var(--light);
            border-radius: 8px;
            padding: 25px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
            transition: transform 0.3s;
        }
        
        .dashboard-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        
        .dashboard-card h2 {
            color: var(--secondary);
            font-size: 18px;
            margin-bottom: 15px;
            padding-bottom: 10px;
            border-bottom: 1px solid var(--gray);
            display: flex;
            align-items: center;
        }
        
        .dashboard-card h2 i {
            margin-right: 10px;
            color: var(--primary);
        }
        
        .dashboard-card p {
            color: var(--text-muted);
            font-size: 14px;
            line-height: 1.5;
            margin-bottom: 15px;
        }
        
        .dashboard-card ul {
            list-style-type: none;
            padding-left: 0;
        }
        
        .dashboard-card ul li {
            padding: 10px 0;
            border-bottom: 1px solid var(--gray);
            display: flex;
            align-items: center;
        }
        
        .dashboard-card ul li:last-child {
            border-bottom: none;
        }
        
        .dashboard-card ul li i {
            margin-right: 10px;
            color: var(--primary);
        }
        
        .btn-card {
            background-color: var(--primary);
            color: var(--light);
            border: none;
            padding: 8px 15px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
            display: inline-block;
            transition: background-color 0.2s;
            text-decoration: none;
            margin-top: 5px;
        }
        
        .btn-card:hover {
            background-color: var(--primary-dark);
        }
        
        /* For Font Awesome Icons */
        .fas, .far, .fab {
            font-family: "Font Awesome 5 Free"; 
        }
        
        /* Responsive Styles */
        @media (max-width: 768px) {
            .sidebar {
                width: 70px;
                overflow: hidden;
            }
            
            .brand-container {
                padding: 15px 5px;
            }
            
            .brand-logo {
                max-width: 40px;
            }
            
            .brand-tagline, .welcome-text, .username-text, .menu-label, .menu-item span {
                display: none;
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

        /* Link styling for menu items */
        a.menu-item {
            text-decoration: none;
            color: var(--light);
        }

        a.menu-item:hover, a.menu-item:focus {
            text-decoration: none;
            color: var(--light);
        }

        /* Make sure all the anchor tags in the sidebar maintain proper styling */
        .sidebar a {
            text-decoration: none;
            color: inherit;
        }

        /* Sidebar toggle button */
        /* Add these specific CSS rules to enable collapsing */
        .sidebar {
            /* Your existing properties... */
            transform: translateX(0);
            transition: transform 0.3s ease !important;
        }

        .sidebar.collapsed {
            transform: translateX(-100%) !important;
        }

        .content {
            /* Your existing properties... */
            transition: margin-left 0.3s ease !important;
        }

        .content.expanded {
            margin-left: 0 !important;
        }

        /* Sidebar toggle button - always visible */
        .sidebar-toggle {
            display: block;
            position: fixed;
            top: 15px;
            left: 270px; /* Position it just at the edge of the expanded sidebar */
            z-index: 101;
            background-color: var(--primary);
            color: white;
            border: none;
            border-radius: 5px;
            padding: 8px 12px;
            cursor: pointer;
            box-shadow: 0 2px 5px rgba(0,0,0,0.2);
            transition: left 0.3s ease; /* Animate the button position */
        }

        /* When sidebar is collapsed, move button to far left */
        .sidebar-toggle.moved {
            left: 15px;
        }

        /* Change the icon when sidebar is collapsed */
        .sidebar-toggle .fa-times {
            display: none;
        }

        .sidebar-toggle.moved .fa-bars {
            display: none;
        }

        .sidebar-toggle.moved .fa-times {
            display: inline-block;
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

        .dashboard-stats {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 30px;
            margin-bottom: 40px;
        }

        .stat-card {
            background: linear-gradient(135deg, var(--light) 0%, #f8f9fa 100%);
            border-radius: 15px;
            padding: 30px;
            display: flex;
            align-items: center;
            box-shadow: 0 5px 20px rgba(0,0,0,0.08);
            border: 1px solid #e9ecef;
            transition: all 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0,0,0,0.12);
        }

        .stat-icon {
            width: 70px;
            height: 70px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 25px;
            font-size: 2rem;
            color: var(--light);
        }

        .stat-icon.enrolled {
            background: linear-gradient(135deg, #40E0D0, #2fc4b5);
        }

        .stat-icon.completed {
            background: linear-gradient(135deg, #28a745, #20c997);
        }

        .stat-info {
            flex-grow: 1;
        }

        .stat-number {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--secondary);
            margin-bottom: 5px;
        }

        .stat-label {
            font-size: 1.1rem;
            color: var(--text-muted);
            font-weight: 500;
        }

        .alert-message {
            display: block;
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
        /* Quick Access Section Styles */
        .quick-access-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
            margin-top: 20px;
        }

        .quick-access-item {
            display: flex;
            align-items: center;
            padding: 20px;
            background: linear-gradient(135deg, #ffffff 0%, #f8f9fa 100%);
            border-radius: 12px;
            border: 1px solid #e9ecef;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }

        .quick-access-item:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.12);
            border-color: var(--primary);
        }

        .quick-access-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 20px;
            font-size: 1.5rem;
            color: white;
            flex-shrink: 0;
        }

        .quick-access-icon.courses {
            background: linear-gradient(135deg, #40E0D0, #2fc4b5);
        }

        .quick-access-icon.quiz {
            background: linear-gradient(135deg, #ff6b6b, #ee5a52);
        }

        .quick-access-icon.profile {
            background: linear-gradient(135deg, #4ecdc4, #44a08d);
        }

        .quick-access-icon.forum {
            background: linear-gradient(135deg, #667eea, #764ba2);
        }

        .quick-access-content {
            flex-grow: 1;
        }

        .quick-access-content h3 {
            margin: 0 0 5px 0;
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--secondary);
        }

        .quick-access-content p {
            margin: 0;
            font-size: 0.9rem;
            color: var(--text-muted);
            line-height: 1.4;
        }

        .quick-access-arrow {
            color: var(--text-muted);
            font-size: 1rem;
            margin-left: 15px;
            transition: all 0.3s ease;
        }

        .quick-access-item:hover .quick-access-arrow {
            color: var(--primary);
            transform: translateX(5px);
        }

        /* Responsive design for quick access */
        @media (max-width: 768px) {
            .quick-access-grid {
                grid-template-columns: 1fr;
                gap: 15px;
            }
    
            .quick-access-item {
                padding: 15px;
            }
    
            .quick-access-icon {
                width: 50px;
                height: 50px;
                margin-right: 15px;
                font-size: 1.3rem;
            }
    
            .quick-access-content h3 {
                font-size: 1rem;
            }
    
            .quick-access-content p {
                font-size: 0.85rem;
            }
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
            <asp:Label ID="lblMessage" runat="server" Visible="false" CssClass="alert-message"></asp:Label>
            <!-- Sidebar Toggle -->
             <button id="sidebarToggle" type="button" class="sidebar-toggle" onclick="toggleSidebar()">
                    <i class="fas fa-bars"></i>
                    <i class="fas fa-times"></i>
                </button>
            <!-- Sidebar Menu -->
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
                        <asp:Image ID="imgProfilePic" runat="server" />
                    </div>
                    <div class="welcome-text">Hello,</div>
                    <div class="username-text">
                        <asp:Label ID="lblUserName" runat="server"></asp:Label>
                    </div>
                </div>
                
                <div class="menu-items">
                    <div class="menu-label">Main Menu</div>
                    <a href="Lecture - Dashboard.aspx" class="menu-item active">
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
                    <a href="Lecture - Profile.aspx" class="menu-item">
                        <i class="fas fa-user"></i>
                        <span>Profile</span>
                    </a>
                    
                </div>
                
                <asp:Button ID="Button1" runat="server" CssClass="btn-logout" Text="Logout" OnClick="btnLogout_Click" />
            </div>               
            <!-- Content Area -->
            <div class="content">
                <div class="alert-container">
                <asp:Label ID="lblAlert" runat="server" Visible="false" CssClass="alert-message"></asp:Label>
                <div class="content-header">
                    <h1>Dashboard</h1>
                    <p>Welcome to your StudyBro lecturer dashboard</p>
                </div>
                
                    <div class="dashboard-stats">

                <!-- Dashboard Statistics -->
                <!-- Number Of Course Enrolled -->
                <div class="stat-card">
                    <div class="stat-icon enrolled">
                        <i class="fas fa-book"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-number">
                            <asp:Label ID="lblManagedCourses" runat="server" Text="0"></asp:Label>
                        </div>
                        <div class="stat-label">Enrolled Courses</div>
                    </div>
                </div>

                <!-- Number of Students -->
                <div class="stat-card">
                    <div class="stat-icon completed">
                        <i class="fas fa-user"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-number">
                            <asp:Label ID="lblStudentsTaught" runat="server" Text="0"></asp:Label>
                        </div>
                        <div class="stat-label">Number of Students</div>
                    </div>
                </div>
            </div>
                
            <!-- Quick Access Section -->
            <div class="dashboard-card">
                <h2><i class="fas fa-bolt"></i> Quick Access</h2>
                <p>Navigate quickly to your most used features</p>
    
                <div class="quick-access-grid">
                    <!-- Course Management -->
                    <div class="quick-access-item" onclick="location.href='Lecture - Courses.aspx'">
                        <div class="quick-access-icon courses">
                            <i class="fas fa-book"></i>
                        </div>
                        <div class="quick-access-content">
                            <h3>My Courses</h3>
                            <p>Manage and view your courses</p>
                        </div>
                        <div class="quick-access-arrow">
                            <i class="fas fa-chevron-right"></i>
                        </div>
                    </div>

                    <!-- Create Quiz -->
                    <div class="quick-access-item" onclick="location.href='Lecture - CreateQuiz.aspx'">
                        <div class="quick-access-icon quiz">
                            <i class="fas fa-question-circle"></i>
                        </div>
                        <div class="quick-access-content">
                            <h3>Create Quiz</h3>
                            <p>Design quizzes for students</p>
                        </div>
                        <div class="quick-access-arrow">
                            <i class="fas fa-chevron-right"></i>
                        </div>
                    </div>

                    <!-- Profile Settings -->
                    <div class="quick-access-item" onclick="location.href='Lecture - Profile.aspx'">
                        <div class="quick-access-icon profile">
                            <i class="fas fa-user"></i>
                        </div>
                        <div class="quick-access-content">
                            <h3>My Profile</h3>
                            <p>Update your profile information</p>
                        </div>
                        <div class="quick-access-arrow">
                            <i class="fas fa-chevron-right"></i>
                        </div>
                    </div>

                    <!-- Forum -->
                    <div class="quick-access-item" onclick="location.href='Forum.aspx'">
                        <div class="quick-access-icon forum">
                            <i class="fas fa-comments"></i>
                        </div>
                        <div class="quick-access-content">
                            <h3>Forum</h3>
                            <p>Join discussions and help students</p>
                        </div>
                        <div class="quick-access-arrow">
                            <i class="fas fa-chevron-right"></i>
                        </div>
                    </div>
                </div>
            </div>
        <script type="text/javascript">
            window.onload = function () {
                var welcomePanel = document.getElementById('<%= lblAlert.ClientID %>');
                if (welcomePanel) {
                    welcomePanel.style.display = 'block';
                    setTimeout(function () {
                        welcomePanel.classList.remove('show');
                        welcomePanel.classList.add('fade');
                        welcomePanel.style.display = 'none';
                    }, 5000);
                }
            };
        </script>
    </form>
</body>
</html>