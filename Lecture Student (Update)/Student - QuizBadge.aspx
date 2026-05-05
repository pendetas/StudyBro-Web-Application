<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Student - QuizBadge.aspx.cs" Inherits="Lecture_Student__Update_.Student___QuizBadge" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - Quiz Badges</title>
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
        
        /* Quiz Badge styles */
        .container { max-width: 1000px; margin: 0 auto; }
        .header { text-align: center; margin-bottom: 30px; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .header h1 { color: #40E0D0; margin-bottom: 10px; }
        .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; margin-bottom: 30px; }
        .stat-card { background: white; padding: 20px; border-radius: 10px; text-align: center; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .stat-number { font-size: 2rem; font-weight: bold; color: #40E0D0; }
        .quiz-badges-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(350px, 1fr)); gap: 25px; }
        .quiz-badge-card { background: white; padding: 25px; border-radius: 15px; box-shadow: 0 3px 15px rgba(0,0,0,0.1); position: relative; }
        .quiz-badge-card.passed { border: 2px solid #28a745; background: linear-gradient(135deg, #f8fff9, white); }
        .quiz-badge-card.failed { border: 2px solid #dc3545; background: linear-gradient(135deg, #fff8f8, white); }
        .quiz-badge-card.not-taken { border: 2px solid #ffc107; background: linear-gradient(135deg, #fffbf0, white); }
        .quiz-status { position: absolute; top: 10px; right: 10px; padding: 5px 12px; border-radius: 20px; font-size: 0.8rem; font-weight: bold; color: white; }
        .status-passed { background: #28a745; }
        .status-failed { background: #dc3545; }
        .status-pending { background: #ffc107; color: #333; }
        .course-title { font-size: 1.3rem; font-weight: bold; color: #333; margin-bottom: 8px; }
        .course-instructor { color: #666; margin-bottom: 15px; }
        .quiz-details { background: #f8f9fa; padding: 15px; border-radius: 8px; margin-bottom: 20px; }
        .quiz-detail-row { display: flex; justify-content: space-between; margin-bottom: 8px; }
        .badge-preview { text-align: center; margin: 20px 0; }
        .badge-icon { width: 80px; height: 80px; border-radius: 50%; margin: 0 auto 15px; display: flex; align-items: center; justify-content: center; font-size: 2rem; color: white; }
        .badge-icon.earned { background: linear-gradient(45deg, #FFD700, #FFA500); }
        .badge-icon.not-earned { background: #ccc; }
        .badge-name { font-weight: bold; margin-bottom: 10px; }
        .btn { padding: 10px 20px; border: none; border-radius: 5px; cursor: pointer; font-weight: bold; text-decoration: none; display: inline-block; text-align: center; }
        .btn-primary { background: #40E0D0; color: white; }
        .btn-success { background: #28a745; color: white; }
        .btn-warning { background: #ffc107; color: #333; }
        .btn:hover { opacity: 0.9; transform: translateY(-1px); }
        .alert { padding: 15px; margin-bottom: 20px; border-radius: 5px; }
        .alert-success { background: #d4edda; color: #155724; border: 1px solid #c3e6cb; }
        .alert-error { background: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }
        .back-btn { display: inline-block; color: #40E0D0; text-decoration: none; margin-bottom: 20px; font-weight: bold; }
        .back-btn:hover { text-decoration: underline; }
        .no-quizzes { text-align: center; color: #666; padding: 40px; background: white; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        
        /* Quiz Actions Styling */
        .quiz-actions {
            text-align: center;
            margin-top: 15px;
        }
        
        .quiz-actions .btn {
            margin: 5px;
            min-width: 120px;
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
        
        /* Responsive Styles */
        @media (max-width: 768px) {
            .sidebar {
                width: 70px;
                overflow: hidden;
            }
            
            .brand-container {
                padding: 15px 5px;
            }
            
            .logo-text {
                font-size: 1rem;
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
                    <a href="Student - Courses.aspx" class="menu-item">
                        <i class="fas fa-book"></i>
                        <span>Courses</span>
                    </a>
                    <a href="Student - PersonalNotes.aspx" class="menu-item">
                        <i class="fas fa-sticky-note"></i>
                        <span>My Notes</span>
                    </a>
                    <a href="Student - QuizBadge.aspx" class="menu-item active">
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
                <asp:Label ID="lblMessage" runat="server" Visible="false" CssClass="alert-message"></asp:Label>

                <div class="container">
                    <asp:Label ID="lblAlert" runat="server" Visible="false" CssClass="alert"></asp:Label>
                    
                    <div class="header">
                        <h1><i class="fas fa-trophy"></i> Quiz Achievement Badges</h1>
                        <p>Earn badges by passing course quizzes!</p>
                       
                    </div>
                    
                    <div class="stats">
                        <div class="stat-card">
                            <div class="stat-number"><asp:Label ID="lblTotalQuizzes" runat="server" Text="0"></asp:Label></div>
                            <div>Available Quizzes</div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-number"><asp:Label ID="lblPassedQuizzes" runat="server" Text="0"></asp:Label></div>
                            <div>Passed Quizzes</div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-number"><asp:Label ID="lblEarnedBadges" runat="server" Text="0"></asp:Label></div>
                            <div>Quiz Badges Earned</div>
                        </div>
                    </div>
                    
                    <div class="quiz-badges-grid">
                        <asp:Repeater ID="rptQuizBadges" runat="server" OnItemCommand="rptQuizBadges_ItemCommand">
                            <ItemTemplate>
                                <div class="quiz-badge-card <%# GetQuizStatusClass(Eval("QuizStatus")) %>">
                                    <div class="quiz-status <%# GetStatusBadgeClass(Eval("QuizStatus")) %>">
                                        <%# GetStatusText(Eval("QuizStatus")) %>
                                    </div>
                                    
                                    <div class="course-title"><%# Eval("CourseTitle") %></div>
                                    <div class="course-instructor">
                                        <i class="fas fa-user"></i> <%# Eval("InstructorName") %>
                                    </div>
                                    
                                    <div class="quiz-details">
                                        <div class="quiz-detail-row">
                                            <span><strong>Quiz:</strong></span>
                                            <span><%# Eval("QuizTitle") %></span>
                                        </div>
                                        <div class="quiz-detail-row">
                                            <span><strong>Passing Score:</strong></span>
                                            <span><%# Eval("PassingScore") %>%</span>
                                        </div>
                                        <%# Convert.ToString(Eval("QuizStatus")) == "Passed" ? 
                                            "<div class=\"quiz-detail-row\"><span><strong>Your Score:</strong></span><span style=\"color: #28a745; font-weight: bold;\">" + Eval("Score") + "%</span></div>" : "" %>
                                    </div>
                                    
                                    <div class="badge-preview">
                                        <div class="badge-icon <%# Convert.ToString(Eval("QuizStatus")) == "Passed" ? "earned" : "not-earned" %>">
                                            <i class="fas fa-medal"></i>
                                        </div>
                                        <div class="badge-name">
                                            <%# Eval("BadgeName") != DBNull.Value ? Eval("BadgeName") : Eval("CourseTitle") + " Quiz Master" %>
                                        </div>
                                    </div>
                                    
                                    <!-- Quiz Actions - Fixed Implementation -->
                                    <div class="quiz-actions">
                                        <!-- Show different buttons based on quiz status -->
                                       <asp:Panel ID="pnlPassed" runat="server" Visible='<%# Eval("QuizStatus").ToString() == "Passed" %>'>
                                        <asp:Panel ID="pnlClaimed" runat="server" Visible='<%# Eval("IsClaimed") != DBNull.Value && Convert.ToBoolean(Eval("IsClaimed")) %>'>
                                            <span class="btn btn-success">✓ Badge Claimed</span>
                                        </asp:Panel>
                                        <asp:Panel ID="pnlNotClaimed" runat="server" Visible='<%# Eval("IsClaimed") == DBNull.Value || !Convert.ToBoolean(Eval("IsClaimed")) %>'>
                                            <asp:Button ID="btnClaimBadge" runat="server" 
                                                CssClass="btn btn-success" 
                                                Text="🏆 Claim Badge" 
                                                CommandName="ClaimBadge" 
                                                CommandArgument='<%# Eval("BadgeID") %>'
                                                Visible='<%# Eval("BadgeID") != DBNull.Value %>' />
                                        </asp:Panel>
                                    </asp:Panel>
    
                                    <asp:Panel ID="pnlFailed" runat="server" Visible='<%# Eval("QuizStatus").ToString() == "Failed" %>'>
                                        <a href='<%# "Student - QuizTaking.aspx?courseId=" + Eval("CourseID") %>' class="btn btn-warning">🔄 Retake Quiz</a>
                                    </asp:Panel>
    
                                    <asp:Panel ID="pnlNotTaken" runat="server" Visible='<%# Eval("QuizStatus").ToString() == "Not Taken" %>'>
                                        <a href='<%# "Student - QuizTaking.aspx?courseId=" + Eval("CourseID") %>' class="btn btn-primary">📝 Take Quiz</a>
                                    </asp:Panel>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                        
                        <asp:Panel ID="pnlNoQuizzes" runat="server" Visible="false" CssClass="no-quizzes">
                            <i class="fas fa-clipboard-question" style="font-size: 3rem; margin-bottom: 15px; color: #ccc;"></i>
                            <h3>No Quizzes Available</h3>
                            <p>Complete courses to unlock quizzes and earn badges!</p>
                        </asp:Panel>
                    </div>
                </div>
            </div>
        </div>
    </form>
</body>
</html>