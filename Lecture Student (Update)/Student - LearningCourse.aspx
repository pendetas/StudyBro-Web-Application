<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Student - LearningCourse.aspx.cs" Inherits="Student.LearningCourse" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - Learning Course</title>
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
        
        /* Learning Course Specific Styles */
        .course-header {
            background-color: var(--light);
            border-radius: 10px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }
        
        .course-title {
            font-size: 2.5rem;
            color: var(--secondary);
            margin-bottom: 15px;
            font-weight: 700;
        }
        
        .course-instructor {
            font-size: 1.2rem;
            color: var(--primary);
            margin-bottom: 10px;
            display: flex;
            align-items: center;
        }
        
        .course-instructor i {
            margin-right: 8px;
        }
        
        .course-description {
            font-size: 1.1rem;
            color: var(--text-muted);
            line-height: 1.6;
            margin-bottom: 20px;
        }
        
        /* NEW: Lesson indicator styles */
        .lesson-indicator {
            background: linear-gradient(135deg, var(--primary-light), var(--primary));
            color: var(--light);
            padding: 10px 20px;
            border-radius: 25px;
            display: inline-block;
            font-weight: 600;
            margin-bottom: 15px;
            font-size: 0.9rem;
        }
        
        .progress-section {
            background: linear-gradient(90deg, var(--primary-light), var(--primary));
            padding: 15px 20px;
            border-radius: 8px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .progress-info {
            color: var(--light);
        }
        
        .progress-text {
            font-size: 1.1rem;
            font-weight: 600;
        }
        
        .progress-percentage {
            font-size: 2rem;
            font-weight: 700;
        }
        
        .progress-bar-container {
            flex-grow: 1;
            margin: 0 20px;
        }
        
        .progress-bar {
            background-color: rgba(255, 255, 255, 0.3);
            border-radius: 20px;
            height: 12px;
            overflow: hidden;
        }
        
        .progress-fill {
            background-color: var(--light);
            height: 100%;
            border-radius: 20px;
            transition: width 0.5s ease;
        }
        
        .learning-content {
            background-color: var(--light);
            border-radius: 10px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }
        
        .content-section {
            margin-bottom: 30px;
        }
        
        .section-title {
            font-size: 1.5rem;
            color: var(--secondary);
            margin-bottom: 15px;
            padding-bottom: 10px;
            border-bottom: 2px solid var(--primary);
            display: flex;
            align-items: center;
        }
        
        .section-title i {
            margin-right: 10px;
            color: var(--primary);
        }
        
        .text-content {
            font-size: 1rem;
            line-height: 1.8;
            color: var(--secondary);
            margin-bottom: 20px;
        }
        
        .video-container {
            background-color: var(--gray);
            border-radius: 10px;
            padding: 20px;
            text-align: center;
            margin-bottom: 20px;
        }
        
        .video-player {
            width: 100%;
            max-width: 800px;
            height: 450px;
            border-radius: 8px;
        }
        
        .video-placeholder {
            background: linear-gradient(135deg, var(--primary-light), var(--primary));
            color: var(--light);
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            height: 450px;
            border-radius: 8px;
            font-size: 1.2rem;
        }
        
        .video-placeholder i {
            font-size: 4rem;
            margin-bottom: 15px;
            opacity: 0.8;
        }
        
        .completion-section {
            background-color: var(--light);
            border-radius: 10px;
            padding: 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
            text-align: center;
        }
        
        .completion-title {
            font-size: 1.5rem;
            color: var(--secondary);
            margin-bottom: 15px;
        }
        
        .completion-text {
            color: var(--text-muted);
            margin-bottom: 25px;
            font-size: 1.1rem;
        }
        
        .btn-complete,
        #btnMarkComplete {
            background: linear-gradient(135deg, #40E0D0, #2fc4b5) !important;
            color: white !important;
            border: none !important;
            padding: 15px 40px !important;
            border-radius: 50px !important;
            font-size: 1.2rem !important;
            font-weight: 600 !important;
            cursor: pointer !important;
            transition: all 0.3s ease;
            text-transform: uppercase;
            letter-spacing: 1px;
            box-shadow: 0 4px 15px rgba(64, 224, 208, 0.3) !important;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif !important;
        }
        
        .btn-complete:hover,
        #btnMarkComplete:hover {
            background: linear-gradient(135deg, #2fc4b5, #40E0D0) !important;
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(64, 224, 208, 0.4) !important;
            color: white !important;
        }
        
        .btn-complete:disabled,
        #btnMarkComplete:disabled {
            background: linear-gradient(135deg, #40E0D0, #2fc4b5) !important;
            color: white !important;
            cursor: not-allowed !important;
            transform: none;
            box-shadow: 0 4px 15px rgba(64, 224, 208, 0.2) !important;
            opacity: 1 !important;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif !important;
            font-weight: 600 !important;
        }
        
        .navigation-buttons {
            display: flex;
            justify-content: space-between;
            margin-top: 20px;
        }
        
        .btn-nav {
            background-color: var(--gray-dark);
            color: var(--secondary);
            border: none;
            padding: 12px 25px;
            border-radius: 5px;
            font-size: 1rem;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
        }
        
        .btn-nav:hover {
            background-color: var(--primary);
            color: var(--light);
            text-decoration: none;
        }
        
        .btn-nav i {
            margin-right: 8px;
        }
        
        .btn-nav.next i {
            margin-left: 8px;
            margin-right: 0;
        }
        
        /* Alert Messages - Higher specificity */
        .alert {
            padding: 15px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-weight: 500;
        }
        
        .alert-success, 
        .content .alert-success,
        #pnlSuccess {
            background: linear-gradient(135deg, #40E0D0, #2fc4b5) !important;
            border: 1px solid #40E0D0 !important;
            color: white !important;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif !important;
            font-size: 15px !important;
            font-weight: 600 !important;
        }
        
        .alert-success i,
        #pnlSuccess i {
            color: white !important;
        }
        
        .alert-error {
            background-color: rgba(220, 53, 69, 0.1);
            border: 1px solid rgba(220, 53, 69, 0.2);
            color: #dc3545;
        }

        /* Lesson Navigation Styles */
        .lesson-navigation {
            background-color: var(--light);
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }

        .nav-container {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .nav-info {
            text-align: center;
            flex-grow: 1;
            margin: 0 20px;
        }

        .nav-text {
            color: var(--text-muted);
            font-size: 0.9rem;
            margin-bottom: 5px;
        }

        .nav-text i {
            margin-right: 5px;
        }

        .nav-subtext {
            font-size: 0.8rem;
            color: var(--primary);
            font-weight: 600;
        }

        /* Navigation Button Styles */
        .nav-btn {
            padding: 12px 25px;
            border: none;
            border-radius: 8px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-transform: none;
            letter-spacing: normal;
            min-width: 150px;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .prev-btn {
            background-color: var(--gray-dark);
            color: var(--secondary);
        }

        .prev-btn:hover:not(:disabled) {
            background-color: var(--primary);
            color: var(--light);
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(64, 224, 208, 0.2);
        }

        .next-btn {
            background-color: var(--primary);
            color: var(--light);
        }

        .next-btn:hover:not(:disabled) {
            background-color: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(64, 224, 208, 0.3);
        }

        .nav-btn:disabled {
            background-color: var(--gray) !important;
            color: var(--text-muted) !important;
            cursor: not-allowed !important;
            transform: none !important;
            box-shadow: none !important;
            opacity: 0.6;
        }

        /* Enhanced button completion styles for different states */
        .btn-secondary {
            background: linear-gradient(135deg, #6c757d, #5a6268) !important;
            color: var(--light) !important;
            border: none !important;
        }

        .btn-secondary:hover {
            background: linear-gradient(135deg, #5a6268, #6c757d) !important;
            color: var(--light) !important;
        }

        .btn-secondary:disabled {
            background: linear-gradient(135deg, #6c757d, #5a6268) !important;
            color: var(--light) !important;
            opacity: 0.7 !important;
        }
        
        /* Responsive */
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
                padding: 20px;
            }

            .sidebar-toggle {
                left: 80px;
            }

            .sidebar-toggle.moved {
                left: 15px;
            }
            
            .course-title {
                font-size: 2rem;
            }
            
            .video-player, .video-placeholder {
                height: 250px;
            }
            
            .navigation-buttons {
                flex-direction: column;
                gap: 10px;
            }

            /* Responsive Navigation */
            .nav-container {
                flex-direction: column;
                gap: 15px;
            }
            
            .nav-info {
                margin: 0;
                order: -1;
            }
            
            .nav-btn {
                min-width: 200px;
            }
        }
    </style>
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
                    <a href="Forum.aspx" class="menu-item">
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
                <!-- Alert Messages -->
                <asp:Panel ID="pnlSuccess" runat="server" CssClass="alert alert-success" Visible="false">
                    <i class="fas fa-check-circle"></i>&nbsp; 
                    <asp:Label ID="lblSuccess" runat="server"></asp:Label>
                </asp:Panel>
                
                <asp:Panel ID="pnlError" runat="server" CssClass="alert alert-error" Visible="false">
                    <i class="fas fa-exclamation-circle"></i>&nbsp; 
                    <asp:Label ID="lblError" runat="server"></asp:Label>
                </asp:Panel>
                
                <!-- Course Header -->
                <div class="course-header">
                    <h1 class="course-title">
                        <asp:Label ID="lblCourseTitle" runat="server" Text="Course Title"></asp:Label>
                    </h1>
                    <div class="course-instructor">
                        <i class="fas fa-user-tie"></i>
                        Instructor: <asp:Label ID="lblInstructor" runat="server" Text="Instructor Name"></asp:Label>
                    </div>
                    <p class="course-description">
                        <asp:Label ID="lblDescription" runat="server" Text="Course description will be loaded here..."></asp:Label>
                    </p>
                    
                    <!-- Current Lesson Indicator -->
                    <div class="lesson-indicator">
                        <i class="fas fa-bookmark"></i>
                        <asp:Label ID="lblCurrentLesson" runat="server" Text="Lesson 1 of 4"></asp:Label>
                    </div>
                    
                    <!-- Progress Section -->
                    <div class="progress-section">
                        <div class="progress-info">
                            <div class="progress-text">Your Progress</div>
                            <div class="progress-percentage">
                                <asp:Label ID="lblProgressPercentage" runat="server" Text="0"></asp:Label>%
                            </div>
                        </div>
                        <div class="progress-bar-container">
                            <div class="progress-bar">
                                <div class="progress-fill" style="width: 0%;" id="progressBar" runat="server"></div>
                            </div>
                        </div>
                        <div class="progress-info">
                            <div class="progress-text">Complete</div>
                        </div>
                    </div>
                </div>
                
                <!-- Lesson Navigation Section -->
                <div class="lesson-navigation">
                    <div class="nav-container">
                        <!-- Previous Lesson Button -->
                        <asp:Button ID="btnPrevLesson" runat="server" 
                                   Text="← Previous Lesson" 
                                   OnClick="btnPrevLesson_Click"
                                   CssClass="nav-btn prev-btn" />
                        
                        <!-- Navigation Info -->
                        <div class="nav-info">
                            <div class="nav-text">
                                <i class="fas fa-info-circle"></i>
                                Navigate between unlocked lessons
                            </div>
                            <div class="nav-subtext">
                                Complete lessons to unlock new content
                            </div>
                        </div>
                        
                        <!-- Next Lesson Button -->
                        <asp:Button ID="btnNextLesson" runat="server" 
                                   Text="Next Lesson →" 
                                   OnClick="btnNextLesson_Click"
                                   CssClass="nav-btn next-btn" />
                    </div>
                </div>
                
                <!-- Learning Content -->
                <div class="learning-content">
                    <!-- Text Content Section -->
                    <div class="content-section">
                        <h2 class="section-title">
                            <i class="fas fa-book-open"></i>
                            <!-- Dynamic lesson title -->
                            <asp:Label ID="lblMaterialTitle" runat="server" Text="Learning Material"></asp:Label>
                        </h2>
                        <div class="text-content">
                            <asp:Label ID="lblLearningContent" runat="server" 
                                Text="<p>Welcome to this comprehensive course! This lesson will cover the fundamental concepts you need to master.</p>
                                <p>In this section, you will learn:</p>
                                <ul>
                                    <li>Core concepts and principles</li>
                                    <li>Practical applications and examples</li>
                                    <li>Best practices and common patterns</li>
                                    <li>Hands-on exercises to reinforce learning</li>
                                </ul>
                                <p>Take your time to read through the material and watch the accompanying video for a complete understanding of the topics covered.</p>"></asp:Label>
                        </div>
                    </div>
                    
                    <!-- Video Section -->
                    <div class="content-section">
                        <h2 class="section-title">
                            <i class="fas fa-video"></i>
                            Course Video
                        </h2>
                        <div class="video-container">
                            <!-- Video Player Panel - Now handles both embedded and direct videos -->
                            <asp:Panel ID="pnlVideoPlayer" runat="server" Visible="false">
                                <!-- This will be dynamically populated by C# code -->
                                <!-- For direct video files -->
                                <video class="video-player" controls style="display:none;" id="directVideoPlayer" runat="server">
                                    <source runat="server" id="videoSource" type="video/mp4">
                                    Your browser does not support the video tag.
                                </video>
                                <!-- For embedded videos (YouTube, Vimeo) - content added dynamically -->
                            </asp:Panel>
                            
                            <asp:Panel ID="pnlVideoPlaceholder" runat="server" Visible="true">
                                <div class="video-placeholder">
                                    <i class="fas fa-play-circle"></i>
                                    <div>No video available for this lesson</div>
                                    <small>Continue with the reading material below</small>
                                </div>
                            </asp:Panel>
                        </div>
                    </div>
                </div>
                
                <!-- Completion Section -->
                <div class="completion-section">
                    <h2 class="completion-title">Mark Lesson as Complete</h2>
                    <p class="completion-text">
                        Have you finished reading the material and watching the video? 
                        Click the button below to mark this lesson as complete and update your progress.
                    </p>
                    
                    <asp:Button ID="btnMarkComplete" runat="server" 
                        CssClass="btn-complete" 
                        Text="Mark as Complete (+25%)" 
                        OnClick="btnMarkComplete_Click" />
                    
                    <div class="navigation-buttons">
                        <a href="Student - Courses.aspx" class="btn-nav">
                            <i class="fas fa-arrow-left"></i>
                            Back to Courses
                        </a>
                        <asp:HyperLink ID="lnkTakeQuiz" runat="server" CssClass="btn-nav next">
                            Take Quiz
                            <i class="fas fa-arrow-right"></i>
                        </asp:HyperLink>
                    </div>
                </div>
            </div>
        </div>
    </form>  
</body>
</html>