<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Admin - AccountManagement.aspx.cs" Inherits="Lecture_Student_Update.Admin___AccountManagement" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Account Management - StudyBro Admin</title>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    
    <!-- Bootstrap CSS -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/css/bootstrap.min.css" rel="stylesheet" />
    <!-- Font Awesome -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet" />
    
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

        /* Enhanced Sidebar - Matching Dashboard */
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

        /* Filter Section */
        .filters-section {
            background: white;
            border-radius: 12px;
            padding: 25px;
            margin-bottom: 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.08);
        }

        .search-section {
            display: flex;
            gap: 15px;
            margin-bottom: 0;
            align-items: end;
        }

        .search-box, .form-control, .form-select {
            padding: 12px 16px;
            border: 2px solid var(--gray-light);
            border-radius: 8px;
            font-size: 14px;
            transition: border-color 0.2s;
        }

        .search-box:focus, .form-control:focus, .form-select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 0.2rem rgba(78, 205, 196, 0.25);
        }

        .btn-primary {
            background-color: var(--primary);
            border-color: var(--primary);
            font-weight: 600;
            padding: 12px 20px;
            border-radius: 8px;
            transition: all 0.2s;
        }

        .btn-primary:hover {
            background-color: var(--primary-dark);
            border-color: var(--primary-dark);
        }

        .btn-outline-secondary {
            color: var(--text-dark);
            border-color: var(--gray-light);
            padding: 12px 20px;
            border-radius: 8px;
            transition: all 0.2s;
        }

        .btn-outline-secondary:hover {
            background-color: #dee2e6;
            border-color: #dee2e6;
            color: var(--text-dark);
        }

        /* Users Table Section */
        .users-table-section {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 10px rgba(0,0,0,0.08);
        }

        .table-header {
            background: var(--primary);
            color: white;
            padding: 1rem 1.5rem;
            font-weight: 600;
        }

        .table-header i {
            margin-right: 0.5rem;
        }

        /* GridView Styles */
        .users-grid {
            width: 100%;
            border-collapse: collapse;
            background: white;
            margin: 0;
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
            border: none;
        }

        .users-grid td {
            padding: 15px 12px;
            text-align: left;
            border-bottom: 1px solid var(--gray-light);
            vertical-align: middle;
        }

        .users-grid tr:hover {
            background-color: rgba(78, 205, 196, 0.05);
        }

        .users-grid tr:last-child td {
            border-bottom: none;
        }

        /* Profile image styles */
        .profile-img {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            object-fit: cover;
            border: 2px solid var(--gray-light);
        }

        .default-profile-table {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background-color: var(--gray-light);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--text-muted);
            font-size: 18px;
            border: 2px solid var(--gray-light);
        }

        .user-info {
            display: flex;
            flex-direction: column;
        }

        .user-name {
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 0.25rem;
        }

        .username-text-table {
            font-size: 12px;
            color: var(--text-muted);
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

        .action-buttons .btn {
            padding: 8px 12px;
            font-size: 12px;
            font-weight: 600;
            margin-right: 0.25rem;
            border-radius: 6px;
            transition: all 0.2s;
        }

        .btn-edit {
            background: #17a2b8;
            border-color: #17a2b8;
            color: white;
        }

        .btn-edit:hover {
            background: #138496;
            border-color: #138496;
        }

        .btn-delete {
            background: var(--danger);
            border-color: var(--danger);
            color: white;
        }

        .btn-delete:hover {
            background: #c82333;
            border-color: #c82333;
        }

        /* Modal Styles */
        .modal-header {
            background: var(--primary);
            color: white;
        }

        .modal-header .btn-close {
            filter: brightness(0) invert(1);
        }

        .form-label {
            font-weight: 600;
            color: var(--text-dark);
        }

        .profile-picture-section {
            text-align: center;
            padding: 1.5rem;
            background: #f8f9fa;
            border-radius: 8px;
            margin-bottom: 1.5rem;
        }

        .profile-picture-preview {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            object-fit: cover;
            margin-bottom: 1rem;
            border: 4px solid #e9ecef;
        }

        .file-upload-text {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 0.5rem;
        }

        .username-readonly {
            background-color: #e9ecef;
            opacity: 1;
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
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
        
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
                    <a href="Admin - Dashboard.aspx" class="menu-item">
                        <i class="fas fa-tachometer-alt"></i>
                        <span>Dashboard</span>
                    </a>
                    <a href="Admin - AccountManagement.aspx" class="menu-item active">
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
                    <h1 class="content-title">
                        <i class="fas fa-users me-2"></i>Account Management
                    </h1>
                    <p class="content-subtitle">Manage user accounts, roles, and profile pictures</p>
                </div>
                
                <!-- Filters Section -->
                <div class="filters-section">
                    <div class="row align-items-end">
                        <div class="col-md-3">
                            <label for="ddlRoleFilter" class="form-label">Filter by Role:</label>
                            <asp:DropDownList ID="ddlRoleFilter" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlRoleFilter_SelectedIndexChanged">
                                <asp:ListItem Text="All Roles" Value=""></asp:ListItem>
                                <asp:ListItem Text="Admin" Value="Admin"></asp:ListItem>
                                <asp:ListItem Text="Lecturer" Value="Lecturer"></asp:ListItem>
                                <asp:ListItem Text="Student" Value="Student"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="col-md-6">
                            <label for="txtSearch" class="form-label">Search Users:</label>
                            <div class="input-group">
                                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" placeholder="Search by name, username, or email..."></asp:TextBox>
                                <asp:Button ID="btnSearch" runat="server" CssClass="btn btn-outline-secondary" Text="Search" OnClick="btnSearch_Click" />
                            </div>
                        </div>
                        <div class="col-md-3">
                            <button type="button" class="btn btn-primary w-100" data-bs-toggle="modal" data-bs-target="#addUserModal">
                                <i class="fas fa-plus me-2"></i>Add New User
                            </button>
                        </div>
                    </div>
                </div>
                
                <!-- Users Table Section -->
                <div class="users-table-section">
                    <div class="table-header">
                        <i class="fas fa-table"></i>User Accounts
                    </div>
                    <div class="table-responsive">
                        <asp:GridView ID="gvUsers" runat="server" CssClass="table users-grid table-hover" 
                                      AutoGenerateColumns="false" DataKeyNames="UserId" 
                                      OnRowCommand="gvUsers_RowCommand" OnRowDataBound="gvUsers_RowDataBound">
                            <Columns>
                                <asp:TemplateField HeaderText="Profile">
                                    <ItemTemplate>
                                        <asp:Panel runat="server" ID="pnlProfileImage">
                                            <asp:Image ID="imgProfile" runat="server" CssClass="profile-img"
                                                       ImageUrl='<%# Eval("ProfilePicture") %>' 
                                                       Visible='<%# !String.IsNullOrEmpty(Eval("ProfilePicture")?.ToString()) %>' />
                                            <div class="default-profile-table" 
                                                 style='<%# String.IsNullOrEmpty(Eval("ProfilePicture")?.ToString()) ? "display: flex;" : "display: none;" %>'>
                                                <i class="fas fa-user"></i>
                                            </div>
                                        </asp:Panel>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                
                                <asp:TemplateField HeaderText="ID">
                                    <ItemTemplate>
                                        <%# Eval("UserId") %>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                
                                <asp:TemplateField HeaderText="Name">
                                    <ItemTemplate>
                                        <div class="user-info">
                                            <div class="user-name"><%# Eval("FullName") %></div>
                                            <div class="username-text-table">@<%# Eval("Username") %></div>
                                        </div>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                
                                <asp:TemplateField HeaderText="Email">
                                    <ItemTemplate>
                                        <%# Eval("Email") %>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                
                                <asp:TemplateField HeaderText="Role">
                                    <ItemTemplate>
                                        <span class='role-badge role-<%# Eval("UserType").ToString().ToLower() %>'>
                                            <%# Eval("UserType") %>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                
                                <asp:TemplateField HeaderText="Date of Birth">
                                    <ItemTemplate>
                                        <%# Eval("DateOfBirth") != DBNull.Value ? Convert.ToDateTime(Eval("DateOfBirth")).ToString("MMM dd, yyyy") : "N/A" %>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                
                                
                                
                                <asp:TemplateField HeaderText="Actions">
                                    <ItemTemplate>
                                        <div class="action-buttons">
                                            <asp:Button ID="btnEdit" runat="server" CssClass="btn btn-edit btn-sm" 
                                                        Text="Edit" CommandName="EditUser" CommandArgument='<%# Eval("UserId") %>' />
                                            <asp:Button ID="btnDelete" runat="server" CssClass="btn btn-delete btn-sm" 
                                                        Text="Delete" CommandName="DeleteUser" CommandArgument='<%# Eval("UserId") %>'
                                                        OnClientClick="return confirm('Are you sure you want to delete this user?');" />
                                        </div>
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
                </div>
            </div>
        </div>
        
        <!-- Add User Modal -->
        <div class="modal fade" id="addUserModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">
                            <i class="fas fa-user-plus me-2"></i>Add New User
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="txtFullName" class="form-label">Full Name *</label>
                                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" placeholder="Enter full name"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvFullName" runat="server" ControlToValidate="txtFullName" 
                                                                ErrorMessage="Full name is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="AddUser" />
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="txtUsername" class="form-label">Username *</label>
                                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Enter username"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvUsername" runat="server" ControlToValidate="txtUsername" 
                                                                ErrorMessage="Username is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="AddUser" />
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="txtEmail" class="form-label">Email *</label>
                                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" placeholder="Enter email address"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" 
                                                                ErrorMessage="Email is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="AddUser" />
                                    <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" 
                                                                    ValidationExpression="^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$" 
                                                                    ErrorMessage="Invalid email format" CssClass="text-danger" Display="Dynamic" ValidationGroup="AddUser" />
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="txtPassword" class="form-label">Password *</label>
                                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Enter password"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword" 
                                                                ErrorMessage="Password is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="AddUser" />
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="ddlUserType" class="form-label">Role *</label>
                                    <asp:DropDownList ID="ddlUserType" runat="server" CssClass="form-select">
                                        <asp:ListItem Text="Select Role" Value=""></asp:ListItem>
                                        <asp:ListItem Text="Admin" Value="Admin"></asp:ListItem>
                                        <asp:ListItem Text="Lecturer" Value="Lecturer"></asp:ListItem>
                                        <asp:ListItem Text="Student" Value="Student"></asp:ListItem>
                                    </asp:DropDownList>
                                    <asp:RequiredFieldValidator ID="rfvUserType" runat="server" ControlToValidate="ddlUserType" 
                                                                ErrorMessage="Role is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="AddUser" />
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="txtDateOfBirth" class="form-label">Date of Birth *</label>
                                    <asp:TextBox ID="txtDateOfBirth" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvDateOfBirth" runat="server" ControlToValidate="txtDateOfBirth" 
                                                                ErrorMessage="Date of birth is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="AddUser" />
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <asp:Button ID="btnAddUser" runat="server" CssClass="btn btn-primary" Text="Add User" 
                                    OnClick="btnAddUser_Click" ValidationGroup="AddUser" />
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Edit User Modal -->
        <div class="modal fade" id="editUserModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">
                            <i class="fas fa-user-edit me-2"></i>Edit User
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <asp:HiddenField ID="hfEditUserId" runat="server" />
                        
                        <!-- Profile Picture Section -->
                        <div class="profile-picture-section">
                            <h6 class="mb-3">Profile Picture</h6>
                            <div class="mb-3">
                                <asp:Image ID="imgEditProfilePicture" runat="server" CssClass="profile-picture-preview" 
                                           ImageUrl="https://via.placeholder.com/120" />
                            </div>
                            <div class="mb-3">
                                <asp:FileUpload ID="fileEditProfilePicture" runat="server" CssClass="form-control form-control-sm" />
                                <div class="file-upload-text">
                                    Choose a new profile picture<br/>
                                    Max file size: 2MB. Supported formats: JPG, PNG
                                </div>
                            </div>
                            <div class="mb-2">
                                <asp:Button ID="btnUploadProfilePicture" runat="server" CssClass="btn btn-outline-primary btn-sm me-2" 
                                            Text="Upload" OnClick="btnUploadProfilePicture_Click" />
                                <asp:Button ID="btnDeleteProfilePicture" runat="server" CssClass="btn btn-outline-danger btn-sm" 
                                            Text="Delete" OnClick="btnDeleteProfilePicture_Click" Visible="false"
                                            OnClientClick="return confirm('Are you sure you want to delete the profile picture?');" />
                            </div>
                        </div>
                        
                        <hr />
                        
                        <!-- User Information Section -->
                        <h6 class="mb-3">User Information</h6>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="txtEditFullName" class="form-label">Full Name *</label>
                                    <asp:TextBox ID="txtEditFullName" runat="server" CssClass="form-control"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvEditFullName" runat="server" ControlToValidate="txtEditFullName" 
                                                                ErrorMessage="Full name is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="EditUser" />
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label">Username</label>
                                    <div class="form-control username-readonly">
                                        <asp:Label ID="lblEditUsername" runat="server" CssClass="me-2"></asp:Label>
                                        <small class="text-muted">(Cannot be changed)</small>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="txtEditEmail" class="form-label">Email *</label>
                                    <asp:TextBox ID="txtEditEmail" runat="server" CssClass="form-control" TextMode="Email"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvEditEmail" runat="server" ControlToValidate="txtEditEmail" 
                                                                ErrorMessage="Email is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="EditUser" />
                                    <asp:RegularExpressionValidator ID="revEditEmail" runat="server" ControlToValidate="txtEditEmail" 
                                                                    ValidationExpression="^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$" 
                                                                    ErrorMessage="Invalid email format" CssClass="text-danger" Display="Dynamic" ValidationGroup="EditUser" />
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="txtEditPassword" class="form-label">New Password</label>
                                    <asp:TextBox ID="txtEditPassword" runat="server" CssClass="form-control" TextMode="Password"></asp:TextBox>
                                    <small class="form-text text-muted">Leave blank to keep current password</small>
                                </div>
                            </div>
                        </div>
                        
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="ddlEditUserType" class="form-label">Role *</label>
                                    <asp:DropDownList ID="ddlEditUserType" runat="server" CssClass="form-select">
                                        <asp:ListItem Text="Admin" Value="Admin"></asp:ListItem>
                                        <asp:ListItem Text="Lecturer" Value="Lecturer"></asp:ListItem>
                                        <asp:ListItem Text="Student" Value="Student"></asp:ListItem>
                                    </asp:DropDownList>
                                    <asp:RequiredFieldValidator ID="rfvEditUserType" runat="server" ControlToValidate="ddlEditUserType" 
                                                                ErrorMessage="Role is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="EditUser" />
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="txtEditDateOfBirth" class="form-label">Date of Birth *</label>
                                    <asp:TextBox ID="txtEditDateOfBirth" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvEditDateOfBirth" runat="server" ControlToValidate="txtEditDateOfBirth" 
                                                                ErrorMessage="Date of birth is required" CssClass="text-danger" Display="Dynamic" ValidationGroup="EditUser" />
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <asp:Button ID="btnUpdateUser" runat="server" CssClass="btn btn-primary" Text="Update User" 
                                    OnClick="btnUpdateUser_Click" ValidationGroup="EditUser" />
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Bootstrap JS -->
        <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
        
        <!-- Custom JavaScript -->
        <script type="text/javascript">
            // Function to show edit modal
            function showEditModal() {
                var editModal = new bootstrap.Modal(document.getElementById('editUserModal'));
                editModal.show();
            }

            // Function to hide all modals
            function hideModals() {
                // Hide add user modal
                var addModal = bootstrap.Modal.getInstance(document.getElementById('addUserModal'));
                if (addModal) {
                    addModal.hide();
                }

                // Hide edit user modal
                var editModal = bootstrap.Modal.getInstance(document.getElementById('editUserModal'));
                if (editModal) {
                    editModal.hide();
                }

                // Clear modal backdrops
                setTimeout(function () {
                    var backdrops = document.querySelectorAll('.modal-backdrop');
                    backdrops.forEach(function (backdrop) {
                        backdrop.remove();
                    });
                    document.body.classList.remove('modal-open');
                    document.body.style.paddingRight = '';
                }, 300);
            }

            // Clear form when add modal is closed
            document.addEventListener('DOMContentLoaded', function () {
                var addUserModal = document.getElementById('addUserModal');
                if (addUserModal) {
                    addUserModal.addEventListener('hidden.bs.modal', function () {
                        // Clear add user form
                        var form = document.getElementById('form1');
                        var addInputs = form.querySelectorAll('#addUserModal input[type="text"], #addUserModal input[type="email"], #addUserModal input[type="password"], #addUserModal input[type="date"]');
                        addInputs.forEach(function (input) {
                            input.value = '';
                        });

                        var addSelects = form.querySelectorAll('#addUserModal select');
                        addSelects.forEach(function (select) {
                            select.selectedIndex = 0;
                        });

                        // Clear validation errors
                        var validationSpans = form.querySelectorAll('#addUserModal .text-danger');
                        validationSpans.forEach(function (span) {
                            span.textContent = '';
                        });
                    });
                }

                // Handle file upload preview
                var fileInput = document.querySelector('#<%= fileEditProfilePicture.ClientID %>');
                if (fileInput) {
                    fileInput.addEventListener('change', function (e) {
                        var file = e.target.files[0];
                        if (file) {
                            var reader = new FileReader();
                            reader.onload = function (e) {
                                var imgPreview = document.querySelector('#<%= imgEditProfilePicture.ClientID %>');
                                if (imgPreview) {
                                    imgPreview.src = e.target.result;
                                }
                            };
                            reader.readAsDataURL(file);
                        }
                    });
                }
            });

            // Auto-hide alerts after 5 seconds
            document.addEventListener('DOMContentLoaded', function () {
                setTimeout(function () {
                    var alerts = document.querySelectorAll('.alert');
                    alerts.forEach(function (alert) {
                        var bsAlert = new bootstrap.Alert(alert);
                        setTimeout(function () {
                            if (alert.parentNode) {
                                bsAlert.close();
                            }
                        }, 5000);
                    });
                }, 100);
            });
        </script>
    </form>
</body>
</html>