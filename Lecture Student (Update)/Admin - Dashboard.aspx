<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Admin - Dashboard.aspx.cs" Inherits="Lecture_Student_Update.Admin___Dashboard" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
    <title>Admin Dashboard</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet"/>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css" rel="stylesheet" />

    <style>
        :root {
    --primary: #4ECDC4;
    --primary-dark: #45B7B8;
    --secondary: #333333;
    --light: #ffffff;
    --gray: #f8f9fa;
    --gray-light: #e9ecef;
    --text-dark: #2c3e50;
    --text-muted: #6c757d;
    --success: #28a745;
    --danger: #dc3545;
    --warning: #ffc107;
    --info: #17a2b8;
    --shadow: 0 2px 20px rgba(0,0,0,0.1);
    --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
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
    overflow-x: hidden;
}

.dashboard-container {
    display: flex;
    min-height: 100vh;
}

/* Enhanced Sidebar */
.sidebar {
    width: 280px;
    background: linear-gradient(180deg, #4ECDC4 0%, #45B7B8 100%);
    color: var(--light);
    min-height: 100vh;
    position: fixed;
    left: 0;
    top: 0;
    bottom: 0;
    z-index: 100;
    box-shadow: 4px 0 20px rgba(0,0,0,0.15);
    backdrop-filter: blur(10px);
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
    color: var(--light);
}

.profile-section {
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: 25px 20px;
    border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.profile-image-container {
    width: 80px;
    height: 80px;
    border-radius: 50%;
    margin-bottom: 15px;
    position: relative;
    border: 3px solid rgba(255, 255, 255, 0.3);
    transition: var(--transition);
    overflow: hidden;
}

.profile-image-container:hover {
    transform: scale(1.05);
    border-color: var(--light);
}

.default-profile-icon {
    width: 100%;
    height: 100%;
    background-color: rgba(255, 255, 255, 0.2);
    display: flex;
    justify-content: center;
    align-items: center;
    border-radius: 50%;
}

.default-profile-icon i {
    font-size: 40px;
    color: var(--light);
}

.profile-image {
    width: 100%;
    height: 100%;
    object-fit: cover;
    border-radius: 50%;
}

.welcome-text {
    font-size: 14px;
    opacity: 0.8;
    margin-bottom: 5px;
}

.username-text {
    font-size: 18px;
    font-weight: 600;
    text-align: center;
}

.menu-items {
    padding: 20px 0;
    flex-grow: 1;
}

.menu-label {
    padding: 10px 20px 8px;
    font-size: 12px;
    text-transform: uppercase;
    font-weight: 600;
    opacity: 0.7;
    letter-spacing: 1px;
}

.menu-item {
    padding: 15px 20px;
    cursor: pointer;
    transition: var(--transition);
    display: flex;
    align-items: center;
    border-left: 4px solid transparent;
    color: rgba(255, 255, 255, 0.9);
    position: relative;
    text-decoration: none;
}

.menu-item::before {
    content: '';
    position: absolute;
    left: 0;
    top: 0;
    width: 0;
    height: 100%;
    background: rgba(255, 255, 255, 0.1);
    transition: var(--transition);
}

.menu-item:hover::before {
    width: 100%;
}

.menu-item:hover {
    border-left-color: var(--light);
    color: var(--light);
    transform: translateX(5px);
}

.menu-item.active {
    background-color: rgba(255, 255, 255, 0.15);
    border-left-color: var(--light);
    color: var(--light);
}

.menu-item i {
    margin-right: 15px;
    font-size: 16px;
    width: 20px;
    text-align: center;
    z-index: 1;
    position: relative;
}

.menu-item span {
    z-index: 1;
    position: relative;
}

.btn-logout {
    margin: 20px;
    padding: 12px;
    background-color: rgba(0, 0, 0, 0.2);
    border: 2px solid rgba(255, 255, 255, 0.3);
    border-radius: 8px;
    color: var(--light);
    font-size: 15px;
    cursor: pointer;
    transition: var(--transition);
    text-align: center;
    display: flex;
    align-items: center;
    justify-content: center;
}

.btn-logout:hover {
    background-color: rgba(255, 255, 255, 0.1);
    border-color: var(--light);
    transform: translateY(-2px);
}

.btn-logout {
    margin: 20px;
    padding: 12px;
    background-color: rgba(0, 0, 0, 0.2);
    border: 2px solid rgba(255, 255, 255, 0.3);
    border-radius: 8px;
    color: var(--light);
    font-size: 15px;
    cursor: pointer;
    transition: var(--transition);
    text-align: center;
    display: flex;
    align-items: center;
    justify-content: center;
}

.btn-logout:hover {
    background-color: rgba(255, 255, 255, 0.1);
    border-color: var(--light);
    transform: translateY(-2px);
    color: var(--light);
    text-decoration: none;
}

.btn-logout i {
    margin-right: 8px;
}

/* Main Content */
.main-content {
    margin-left: 280px;
    flex: 1;
    padding: 30px;
    background-color: var(--gray);
}

.content-header {
    margin-bottom: 30px;
}

.content-title {
    font-size: 28px;
    font-weight: 600;
    color: var(--text-dark);
    margin-bottom: 5px;
}

.content-subtitle {
    color: var(--text-muted);
    font-size: 16px;
}

/* Section Styles */
.section {
    background: white;
    border-radius: 12px;
    padding: 25px;
    margin-bottom: 30px;
    box-shadow: 0 2px 10px rgba(0,0,0,0.08);
}

.section h2 {
    font-size: 18px;
    font-weight: 600;
    color: var(--text-dark);
    margin-bottom: 20px;
    display: flex;
    align-items: center;
}

.section h2 i {
    margin-right: 10px;
    color: var(--primary);
}

/* Quick Actions Section */
.quick-actions {
    background: white;
    border-radius: 12px;
    padding: 25px;
    margin-bottom: 30px;
    box-shadow: 0 2px 10px rgba(0,0,0,0.08);
}

.section-title {
    font-size: 18px;
    font-weight: 600;
    color: var(--text-dark);
    margin-bottom: 20px;
    display: flex;
    align-items: center;
}

.section-title i {
    margin-right: 10px;
    color: var(--primary);
}

.action-buttons {
    display: flex;
    gap: 15px;
}

.action-btn {
    padding: 12px 24px;
    border: none;
    border-radius: 8px;
    font-size: 14px;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.3s ease;
    text-transform: none;
}

.btn-purple {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
}

.btn-purple:hover {
    background: linear-gradient(135deg, #5a6fd8 0%, #6a4190 100%);
    transform: translateY(-2px);
    box-shadow: 0 4px 15px rgba(102, 126, 234, 0.4);
}

.btn-pink {
    background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
    color: white;
}

.btn-pink:hover {
    background: linear-gradient(135deg, #ee82f0 0%, #f34560 100%);
    transform: translateY(-2px);
    box-shadow: 0 4px 15px rgba(240, 147, 251, 0.4);
}

/* Statistics Cards */
.stats-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
    gap: 20px;
    margin-bottom: 30px;
}

.stat-card {
    background: white;
    border-radius: 12px;
    padding: 25px;
    box-shadow: 0 2px 10px rgba(0,0,0,0.08);
    text-align: left;
    position: relative;
    overflow: hidden;
}

.stat-card::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 4px;
}

.stat-card.users::before { background: #4ECDC4; }
.stat-card.students::before { background: #2ECC71; }
.stat-card.lecturers::before { background: #F39C12; }
.stat-card.admins::before { background: #E74C3C; }

.stat-icon {
    width: 50px;
    height: 50px;
    border-radius: 12px;
    display: flex;
    align-items: center;
    justify-content: center;
    margin-bottom: 15px;
    font-size: 24px;
}

.stat-card.users .stat-icon {
    background: rgba(78, 205, 196, 0.1);
    color: #4ECDC4;
}

.stat-card.students .stat-icon {
    background: rgba(46, 204, 113, 0.1);
    color: #2ECC71;
}

.stat-card.lecturers .stat-icon {
    background: rgba(243, 156, 18, 0.1);
    color: #F39C12;
}

.stat-card.admins .stat-icon {
    background: rgba(231, 76, 60, 0.1);
    color: #E74C3C;
}

.stat-number {
    font-size: 32px;
    font-weight: bold;
    color: var(--text-dark);
    margin-bottom: 5px;
}

.stat-label {
    color: var(--text-muted);
    font-size: 14px;
}

/* Search Section */
.search-section {
    display: flex;
    gap: 15px;
    margin-bottom: 25px;
    align-items: center;
}

.search-box {
    flex: 1;
    max-width: 400px;
    padding: 12px 16px;
    border: 2px solid var(--gray-light);
    border-radius: 8px;
    font-size: 14px;
    transition: border-color 0.2s;
}

.search-box:focus {
    outline: none;
    border-color: var(--primary);
}

.search-btn, .refresh-btn {
    padding: 12px 20px;
    border: none;
    border-radius: 8px;
    font-size: 14px;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.2s;
}

.search-btn {
    background-color: var(--primary);
    color: white;
}

.search-btn:hover {
    background-color: var(--primary-dark);
}

.refresh-btn {
    background-color: var(--gray-light);
    color: var(--text-dark);
}

.refresh-btn:hover {
    background-color: #dee2e6;
}

/* GridView Styles */
.users-grid {
    width: 100%;
    border-collapse: collapse;
    background: white;
    border-radius: 8px;
    overflow: hidden;
    box-shadow: 0 2px 10px rgba(0,0,0,0.08);
}

.users-grid th {
    background-color: var(--text-dark);
    color: white;
    padding: 15px 12px;
    text-align: left;
    font-weight: 600;
    font-size: 14px;
    text-transform: uppercase;
    letter-spacing: 0.5px;
}

.users-grid td {
    padding: 15px 12px;
    text-align: left;
    border-bottom: 1px solid var(--gray-light);
}

.users-grid tr:hover {
    background-color: rgba(78, 205, 196, 0.05);
}

.users-grid tr:last-child td {
    border-bottom: none;
}

.role-badge {
    padding: 6px 12px;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 600;
    text-transform: capitalize;
}

.role-student {
    background-color: #d4edda;
    color: #155724;
}

.role-lecturer {
    background-color: #fff3cd;
    color: #856404;
}

.role-admin {
    background-color: #f8d7da;
    color: #721c24;
}

.btn {
    padding: 8px 12px;
    border: none;
    border-radius: 6px;
    font-size: 12px;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.2s;
    margin-right: 5px;
}

.btn-edit {
    background-color: var(--primary);
    color: white;
}

.btn-edit:hover {
    background-color: var(--primary-dark);
}

.btn-delete {
    background-color: var(--danger);
    color: white;
}

.btn-delete:hover {
    background-color: #c82333;
}

.btn-delete.disabled {
    background-color: #6c757d;
    cursor: not-allowed;
    opacity: 0.6;
}

/* Role Edit Panel */
.role-edit-panel {
    background: #f8f9fa;
    border: 1px solid var(--gray-light);
    border-radius: 8px;
    padding: 20px;
    margin-top: 20px;
}

.role-edit-panel p {
    margin-bottom: 15px;
}

.role-edit-panel select {
    padding: 8px 12px;
    border: 1px solid var(--gray-light);
    border-radius: 4px;
    font-size: 14px;
}

/* Message Styles */
.message {
    padding: 15px;
    margin-bottom: 20px;
    border-radius: 8px;
    font-size: 14px;
    font-weight: 500;
}

.message.success {
    background-color: #d1e7dd;
    color: #0f5132;
    border: 1px solid #badbcc;
}

.message.error {
    background-color: #f8d7da;
    color: #721c24;
    border: 1px solid #f5c2c7;
}

.message.info {
    background-color: #d1ecf1;
    color: #055160;
    border: 1px solid #b6d4de;
}

/* Responsive Design */
@media (max-width: 768px) {
    .sidebar {
        width: 250px;
        transform: translateX(-100%);
        transition: transform 0.3s;
    }

    .main-content {
        margin-left: 0;
    }

    .stats-grid {
        grid-template-columns: 1fr;
    }

    .action-buttons {
        flex-direction: column;
    }

    .search-section {
        flex-direction: column;
        align-items: stretch;
    }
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
                    <div class="profile-image-container">
                        <!-- Default profile icon (visible when no profile picture) -->
                        <div id="defaultIconDiv" runat="server" class="default-profile-icon">
                            <i class="fas fa-user-shield"></i>
                        </div>
                        <!-- Profile picture (visible when user has uploaded one) -->
                        <asp:Image ID="imgSidebarAvatar" runat="server" CssClass="profile-image" Visible="false" />
                    </div>
                    <div class="welcome-text">Welcome,</div>
                    <div class="username-text">
                        <asp:Label ID="lblAdminName" runat="server" Text="Admin User"></asp:Label>
                    </div>
                </div>
                
                <div class="menu-items">
                    <div class="menu-label">Main Menu</div>
                    <a href="Admin - Dashboard.aspx" class="menu-item active">
                        <i class="fas fa-tachometer-alt"></i>
                        <span>Dashboard</span>
                    </a>
                    <a href="Admin - AccountManagement.aspx" class="menu-item">
                        <i class="fas fa-users"></i>
                        <span>Account Management</span>
                    </a>
                    <a href="Admin - Forum.aspx" class="menu-item">
                        <i class="fas fa-comments"></i>
                        <span>Forum</span>
                    </a>
    
                    <div class="menu-label">Course</div>
                    <a href="Admin - CourseManagement.aspx" class="menu-item">
                        <i class="fas fa-cog"></i>
                        <span>Course Management</span>
                    </a>
    
                    <div class="menu-label">Account</div>
                    <a href="Admin - CustomizeProfile.aspx" class="menu-item">
                        <i class="fas fa-user"></i>
                        <span>Profile</span>
                    </a>
                </div>
                
                <asp:LinkButton ID="btnLogout" runat="server" CssClass="btn-logout" OnClick="btnLogout_Click">
                    <i class="fas fa-sign-out-alt me-2"></i>Logout
                </asp:LinkButton>
            </div>
            
            <!-- Main Content -->
            <div class="main-content">
                <!-- Messages -->
                <asp:Literal ID="litMessage" runat="server"></asp:Literal>
                
                <div class="content-header">
                    <h1 class="content-title">Admin Dashboard</h1>
                    <p class="content-subtitle">Manage users and system settings</p>
                </div>
                
                
                
                <!-- Statistics Cards -->
                <div class="stats-grid">
                    <div class="stat-card users">
                        <div class="stat-icon">
                            <i class="fas fa-users"></i>
                        </div>
                        <div class="stat-number">
                            <asp:Label ID="lblTotalUsers" runat="server" Text="0"></asp:Label>
                        </div>
                        <div class="stat-label">Total Users</div>
                    </div>
                    <div class="stat-card students">
                        <div class="stat-icon">
                            <i class="fas fa-graduation-cap"></i>
                        </div>
                        <div class="stat-number">
                            <asp:Label ID="lblTotalStudents" runat="server" Text="0"></asp:Label>
                        </div>
                        <div class="stat-label">Students</div>
                    </div>
                    <div class="stat-card lecturers">
                        <div class="stat-icon">
                            <i class="fas fa-chalkboard-teacher"></i>
                        </div>
                        <div class="stat-number">
                            <asp:Label ID="lblTotalLecturers" runat="server" Text="0"></asp:Label>
                        </div>
                        <div class="stat-label">Lecturers</div>
                    </div>
                    <div class="stat-card admins">
                        <div class="stat-icon">
                            <i class="fas fa-user-shield"></i>
                        </div>
                        <div class="stat-number">
                            <asp:Label ID="lblTotalAdmins" runat="server" Text="0"></asp:Label>
                        </div>
                        <div class="stat-label">Admins</div>
                    </div>
                </div>
                
                <!-- User Management Section -->
                <div class="section">
                    <h2><i class="fas fa-users"></i>User Management</h2>
                    <div class="search-section">
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="search-box" placeholder="Search users by name, username, or email..."></asp:TextBox>
                        <asp:Button ID="btnSearch" runat="server" Text="Search" OnClick="btnSearch_Click" CssClass="search-btn" />
                        <asp:Button ID="btnRefresh" runat="server" Text="Refresh" OnClick="btnRefresh_Click" CssClass="refresh-btn" />
                    </div>
                    
                    <asp:GridView ID="gvUsers" runat="server" CssClass="users-grid" AutoGenerateColumns="false" 
                        DataKeyNames="UserId" OnRowCommand="gvUsers_RowCommand" OnRowDataBound="gvUsers_RowDataBound">
                        <Columns>
                            <asp:BoundField DataField="UserId" HeaderText="ID" />
                            <asp:BoundField DataField="FullName" HeaderText="Full Name" />
                            <asp:BoundField DataField="Username" HeaderText="Username" />
                            <asp:BoundField DataField="Email" HeaderText="Email" />
                            <asp:TemplateField HeaderText="Role">
                                <ItemTemplate>
                                    <span class='role-badge role-<%# Eval("UserType").ToString().ToLower() %>'>
                                        <%# Eval("UserType") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="DateOfBirth" HeaderText="Date of Birth" DataFormatString="{0:MMM dd, yyyy}" />
                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <asp:Button ID="btnEditRole" runat="server" Text="Edit Role" CssClass="btn btn-edit" 
                                        CommandName="EditRole" CommandArgument='<%# Eval("UserId") %>' />
                                    <asp:Button ID="btnDeleteUser" runat="server" Text="Delete" CssClass="btn btn-delete" 
                                        CommandName="DeleteUser" CommandArgument='<%# Eval("UserId") %>' 
                                        OnClientClick="return confirm('Are you sure you want to delete this user?');" />
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div style="text-align: center; padding: 20px; color: #666;">
                                No users found.
                            </div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
                
                <!-- Role Edit Panel -->
                <asp:Panel ID="pnlRoleEdit" runat="server" Visible="false" CssClass="section">
                    <h2><i class="fas fa-user-edit"></i>Edit User Role</h2>
                    <div class="role-edit-panel">
                        <p><strong>User:</strong> <asp:Label ID="lblEditUserName" runat="server" Text=""></asp:Label></p>
                        <p><strong>Current Role:</strong> <asp:Label ID="lblCurrentRole" runat="server" Text=""></asp:Label></p>
                        <p>
                            <strong>New Role:</strong> 
                            <asp:DropDownList ID="ddlNewRole" runat="server">
                                <asp:ListItem Value="Student">Student</asp:ListItem>
                                <asp:ListItem Value="Lecturer">Lecturer</asp:ListItem>
                                <asp:ListItem Value="Admin">Admin</asp:ListItem>
                            </asp:DropDownList>
                        </p>
                        <p>
                            <asp:Button ID="btnSaveRole" runat="server" Text="Save Changes" OnClick="btnSaveRole_Click" CssClass="btn btn-edit" />
                            <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel" OnClick="btnCancelEdit_Click" CssClass="btn refresh-btn" />
                        </p>
                        <asp:HiddenField ID="hfEditUserID" runat="server" />
                    </div>
                </asp:Panel>
            </div>
        </div>
    </form>
</body>
</html>