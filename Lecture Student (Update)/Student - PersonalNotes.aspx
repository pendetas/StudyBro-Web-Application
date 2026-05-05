<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Student - PersonalNotes.aspx.cs" Inherits="Student.PersonalNotes" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - My Notes</title>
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

        /* Notes Sections */
        .notes-section {
            background: var(--light);
            padding: 25px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-label {
            display: block;
            margin-bottom: 8px;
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
            background: var(--light);
            transition: all 0.3s ease;
            box-sizing: border-box;
        }

        .form-control:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 10px rgba(64, 224, 208, 0.3);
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
        }

        .btn:hover {
            background: linear-gradient(135deg, var(--primary-dark), #008B8B);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(64, 224, 208, 0.4);
        }

        .btn-secondary {
            background: #6c757d;
            color: var(--light);
        }

        .btn-secondary:hover {
            background: #5a6268;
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
                    <a href="Student - PersonalNotes.aspx" class="menu-item active">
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
                <!-- Alert Message -->
                <asp:Label ID="lblMessage" runat="server" Visible="false" CssClass="alert-message"></asp:Label>
                
                <div class="content-header">
                    <h1><i class="fas fa-sticky-note"></i> My Personal Notes</h1>
                    <p>Create and manage your personal study notes and reminders</p>
                </div>
                
                <!-- Add/Edit Note Form -->
                <div class="notes-section">
                    <h3 style="margin-bottom: 15px; color: var(--secondary);">
                        <asp:Label ID="lblFormTitle" runat="server" Text="Add New Note"></asp:Label>
                    </h3>
                    
                    <div class="form-group">
                        <label class="form-label">Note Title</label>
                        <asp:TextBox ID="txtNoteTitle" runat="server" CssClass="form-control" 
                                     placeholder="Enter note title" MaxLength="100"></asp:TextBox>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Note Content</label>
                        <asp:TextBox ID="txtNoteContent" runat="server" CssClass="form-control" 
                                     TextMode="MultiLine" Rows="4" 
                                     placeholder="Enter your study note or reminder..."></asp:TextBox>
                    </div>
                    
                    <asp:Button ID="btnSaveNote" runat="server" Text="Add Note" CssClass="btn" OnClick="btnSaveNote_Click" />
                    <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel" CssClass="btn btn-secondary" 
                               OnClick="btnCancelEdit_Click" Visible="false" />
                    
                    <!-- Hidden field to track editing -->
                    <asp:HiddenField ID="hdnEditingNoteId" runat="server" Value="0" />
                </div>
                
                <!-- Notes List -->
                <div class="notes-section">
                    <h3 style="margin-bottom: 15px; color: var(--secondary);">Your Notes</h3>
                    
                    <asp:Repeater ID="rptPersonalNotes" runat="server">
                        <HeaderTemplate>
                            <div style="display: grid; gap: 15px;">
                        </HeaderTemplate>
                        <ItemTemplate>
                            <div style="background: #fff; border: 1px solid #e0e0e0; border-radius: 8px; padding: 20px; position: relative;">
                                <!-- Note Header -->
                                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px;">
                                    <h4 style="margin: 0; color: var(--secondary); font-size: 18px;">
                                        <%# Eval("noteTitle") %>
                                    </h4>
                                    <div>
                                        <asp:LinkButton ID="btnEdit" runat="server" 
                                                      CommandName="Edit" CommandArgument='<%# Eval("id") %>'
                                                      OnCommand="NoteCommand_Click" 
                                                      style="color: var(--primary); margin-right: 10px; text-decoration: none;">
                                            <i class="fas fa-edit"></i> Edit
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnDelete" runat="server" 
                                                      CommandName="Delete" CommandArgument='<%# Eval("id") %>'
                                                      OnCommand="NoteCommand_Click"
                                                      OnClientClick="return confirm('Are you sure you want to delete this note?');"
                                                      style="color: #dc3545; text-decoration: none;">
                                            <i class="fas fa-trash"></i> Delete
                                        </asp:LinkButton>
                                    </div>
                                </div>
                                
                                <!-- Note Content -->
                                <div style="margin-bottom: 15px;">
                                    <p style="color: var(--secondary); margin: 0; line-height: 1.5;">
                                        <%# Eval("noteContent") %>
                                    </p>
                                </div>
                                
                                <!-- Note Footer -->
                                <div style="font-size: 12px; color: var(--text-muted);">
                                    <i class="fas fa-calendar"></i> 
                                    Created: <%# Convert.ToDateTime(Eval("dateCreated")).ToString("MMM dd, yyyy") %>
                                </div>
                            </div>
                        </ItemTemplate>
                        <FooterTemplate>
                            </div>
                        </FooterTemplate>
                    </asp:Repeater>
                    
                    <!-- No Notes Message -->
                    <asp:Panel ID="pnlNoNotes" runat="server" Visible="false">
                        <div style="text-align: center; padding: 40px; color: var(--text-muted);">
                            <i class="fas fa-sticky-note" style="font-size: 48px; margin-bottom: 15px; opacity: 0.5;"></i>
                            <h3 style="margin-bottom: 10px;">No notes yet</h3>
                            <p>Create your first personal study note using the form above.</p>
                        </div>
                    </asp:Panel>
                </div>
            </div>
        </div>
    </form>
</body>
</html>