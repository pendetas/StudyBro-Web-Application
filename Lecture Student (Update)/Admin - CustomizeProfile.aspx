<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Admin - CustomizeProfile.aspx.cs" Inherits="Lecture_Student_Update.Admin___CustomizeProfile" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Customize Profile - Admin Dashboard</title>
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

        .profile-card {
            background: white;
            border-radius: 12px;
            padding: 30px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            margin-bottom: 20px;
            border: 1px solid rgba(78, 205, 196, 0.1);
            transition: all 0.3s ease;
        }

        .profile-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 25px rgba(0, 0, 0, 0.1);
        }

        .profile-card h2 {
            margin: 0 0 20px 0;
            color: #2c3e50;
            border-bottom: 3px solid #4ecdc4;
            padding-bottom: 10px;
            font-weight: 400;
        }

        .profile-header {
            display: grid;
            grid-template-columns: auto 1fr;
            gap: 30px;
            align-items: start;
            margin-bottom: 30px;
        }

        .profile-picture-section {
            text-align: center;
            min-width: 200px;
        }

        .profile-picture-container {
            position: relative;
            display: inline-block;
            margin-bottom: 20px;
        }

        .profile-picture {
            width: 150px;
            height: 150px;
            border-radius: 50%;
            object-fit: cover;
            border: 4px solid #4ecdc4;
            box-shadow: 0 4px 15px rgba(78, 205, 196, 0.3);
            transition: all 0.3s ease;
        }

        .profile-picture:hover {
            transform: scale(1.05);
            box-shadow: 0 6px 20px rgba(78, 205, 196, 0.4);
        }

        .upload-section {
            background: linear-gradient(135deg, #f8fcfc 0%, #e8f8f7 100%);
            border: 2px dashed #4ecdc4;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 15px;
            text-align: center;
            transition: all 0.3s ease;
        }

        .upload-section:hover {
            background: linear-gradient(135deg, #e8f8f7 0%, #d8f4f3 100%);
            border-color: #44b3ac;
        }

        .upload-section h4 {
            margin: 0 0 10px 0;
            color: #2c3e50;
            font-weight: 600;
        }

        .upload-section p {
            margin: 0 0 15px 0;
            font-size: 13px;
            color: #666;
            font-style: italic;
        }

        .file-input-container {
            position: relative;
            display: inline-block;
            margin-bottom: 10px;
        }

        .file-input-label {
            display: inline-block;
            background: linear-gradient(135deg, #4ecdc4 0%, #44b3ac 100%);
            color: white;
            padding: 8px 16px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 13px;
            transition: all 0.3s ease;
        }

        .file-input-label:hover {
            background: linear-gradient(135deg, #44b3ac 0%, #3a9d96 100%);
            transform: translateY(-1px);
        }

        input[type="file"] {
            display: none;
        }

        .btn-picture {
            padding: 8px 16px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
            transition: all 0.3s ease;
            margin: 5px;
            letter-spacing: 0.5px;
        }

        .btn-upload {
            background: linear-gradient(135deg, #4ecdc4 0%, #44b3ac 100%);
            color: white;
        }

        .btn-upload:hover {
            background: linear-gradient(135deg, #44b3ac 0%, #3a9d96 100%);
            transform: translateY(-1px);
        }

        .btn-delete {
            background: linear-gradient(135deg, #ff6b6b 0%, #ee5a5a 100%);
            color: white;
        }

        .btn-delete:hover {
            background: linear-gradient(135deg, #ee5a5a 0%, #dc4848 100%);
            transform: translateY(-1px);
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: 600;
            color: #2c3e50;
        }

        .form-control {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e9ecef;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s ease;
            box-sizing: border-box;
            background-color: #fff;
        }

        .form-control:focus {
            border-color: #4ecdc4;
            outline: none;
            box-shadow: 0 0 0 3px rgba(78, 205, 196, 0.1);
        }

        .form-control:invalid {
            border-color: #ff6b6b;
        }

        .form-control:valid {
            border-color: #4ecdc4;
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }

        /* Single column form style for full name */
        .form-single {
            display: block;
            width: 100%;
        }

        .btn {
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            text-transform: uppercase;
            transition: all 0.3s ease;
            margin-right: 10px;
            min-width: 120px;
            letter-spacing: 0.5px;
        }

        .btn-save {
            background: linear-gradient(135deg, #4ecdc4 0%, #44b3ac 100%);
            color: white;
            box-shadow: 0 4px 15px rgba(78, 205, 196, 0.3);
        }

        .btn-save:hover {
            background: linear-gradient(135deg, #44b3ac 0%, #3a9d96 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(78, 205, 196, 0.4);
        }

        .btn-cancel {
            background: linear-gradient(135deg, #ff6b6b 0%, #ee5a5a 100%);
            color: white;
            box-shadow: 0 4px 15px rgba(255, 107, 107, 0.3);
        }

        .btn-cancel:hover {
            background: linear-gradient(135deg, #ee5a5a 0%, #dc4848 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(255, 107, 107, 0.4);
        }

        .btn-secondary {
            background: linear-gradient(135deg, #95a5a6 0%, #7f8c8d 100%);
            color: white;
            box-shadow: 0 4px 15px rgba(149, 165, 166, 0.3);
        }

        .btn-secondary:hover {
            background: linear-gradient(135deg, #839192 0%, #6c7b7d 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(149, 165, 166, 0.4);
        }

        .button-group {
            margin-top: 30px;
            text-align: center;
        }

        .message {
            padding: 15px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-weight: 500;
            border-left: 4px solid;
        }

        .message.success {
            background-color: #d1f2eb;
            color: #0e6b5d;
            border-left-color: #4ecdc4;
        }

        .message.error {
            background-color: #ffeaea;
            color: #c53030;
            border-left-color: #ff6b6b;
        }

        .message.info {
            background-color: #e6f7ff;
            color: #1c4e80;
            border-left-color: #4ecdc4;
        }

        .profile-info {
            background: linear-gradient(135deg, #f8fcfc 0%, #e8f8f7 100%);
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 20px;
            border: 1px solid rgba(78, 205, 196, 0.2);
            transition: all 0.3s ease;
        }

        .profile-info:hover {
            transform: translateY(-1px);
            box-shadow: 0 4px 15px rgba(78, 205, 196, 0.15);
        }

        .profile-info h3 {
            margin: 0 0 15px 0;
            color: #2c3e50;
            font-weight: 500;
            display: flex;
            align-items: center;
        }

        .profile-info h3:before {
            content: "👤";
            margin-right: 10px;
            font-size: 18px;
        }

        .profile-info p {
            margin: 8px 0;
            color: #555;
            padding: 5px 0;
        }

        .profile-info p strong {
            color: #2c3e50;
            min-width: 80px;
            display: inline-block;
        }

        .password-section {
            background: linear-gradient(135deg, #fff9e6 0%, #fef7e0 100%);
            border: 2px solid #ffeaa7;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 20px;
            position: relative;
        }

        .password-section:before {
            content: "🔒";
            position: absolute;
            top: 15px;
            right: 20px;
            font-size: 20px;
            opacity: 0.7;
        }

        .password-section h4 {
            margin: 0 0 10px 0;
            color: #b7791f;
            font-weight: 600;
        }

        .password-section p {
            margin: 0 0 15px 0;
            font-size: 13px;
            color: #856404;
            font-style: italic;
        }

        .required {
            color: #ff6b6b;
            font-weight: bold;
        }

        /* Add some subtle animations */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .profile-card, .profile-info {
            animation: fadeIn 0.6s ease-out;
        }

        .profile-info {
            animation-delay: 0.1s;
        }

        .profile-card {
            animation-delay: 0.2s;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .sidebar {
                width: 250px;
                transform: translateX(-100%);
                transition: transform 0.3s;
            }

            .sidebar.mobile-open {
                transform: translateX(0);
            }

            .main-content {
                margin-left: 0;
            }

            .profile-header {
                grid-template-columns: 1fr;
                gap: 20px;
                text-align: center;
            }

            .form-row {
                grid-template-columns: 1fr;
            }

            .btn {
                margin-bottom: 10px;
                width: 100%;
            }

            .profile-card {
                padding: 20px;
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
            <a href="Admin - Dashboard.aspx" class="menu-item">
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
            <a href="Admin - CustomizeProfile.aspx" class="menu-item active">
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
                <!-- Content Header -->
                <div class="content-header">
                    <h1 class="content-title">Customize Profile</h1>
                    <p class="content-subtitle">Update your profile information and settings</p>
                </div>

                <!-- Message Display -->
                <asp:Literal ID="litMessage" runat="server"></asp:Literal>

                <!-- Current Profile Info -->
                <div class="profile-info">
                    <h3>Current Profile Information</h3>
                    <p><strong>Name:</strong> <asp:Label ID="lblCurrentName" runat="server" Text="Loading..."></asp:Label></p>
                    <p><strong>Username:</strong> <asp:Label ID="lblCurrentUsername" runat="server" Text="Loading..."></asp:Label></p>
                    <p><strong>Email:</strong> <asp:Label ID="lblCurrentEmail" runat="server" Text="Loading..."></asp:Label></p>
                    <p><strong>Role:</strong> <asp:Label ID="lblCurrentRole" runat="server" Text="Loading..."></asp:Label></p>
                </div>

                <!-- Profile Customization Card -->
                <div class="profile-card">
                    <h2>Update Profile Information</h2>
                    
                    <div class="profile-header">
                        <!-- Profile Picture Section -->
                        <div class="profile-picture-section">
                            <div class="profile-picture-container">
                                <asp:Image ID="imgProfile" runat="server" CssClass="profile-picture" 
                                           ImageUrl="https://via.placeholder.com/150x150/4ecdc4/ffffff?text=Admin" />
                            </div>
                            
                            <div class="upload-section">
                                <h4>Profile Picture</h4>
                                <p>Upload JPG or PNG files (Max 2MB)</p>
                                
                                <div class="file-input-container">
                                    <asp:FileUpload ID="fileProfilePicture" runat="server" accept=".jpg,.jpeg,.png" />
                                    <label for="<%= fileProfilePicture.ClientID %>" class="file-input-label">Choose File</label>
                                </div>
                                
                                <div>
                                    <asp:Button ID="btnUploadPicture" runat="server" Text="Upload" 
                                               CssClass="btn-picture btn-upload" OnClick="btnUploadPicture_Click" />
                                    <asp:Button ID="btnDeleteProfilePic" runat="server" Text="Delete" 
                                               CssClass="btn-picture btn-delete" OnClick="btnDeleteProfilePic_Click" 
                                               OnClientClick="return confirm('Are you sure you want to delete your profile picture?');" />
                                </div>
                            </div>
                        </div>

                        <!-- Profile Form Section -->
                        <div class="profile-form-section">
                            <!-- Full Name Field -->
                            <div class="form-group form-single">
                                <label for="<%= txtFullName.ClientID %>">Full Name <span class="required">*</span></label>
                                <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" 
                                            placeholder="Enter your full name" required="true" MaxLength="100"></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvFullName" runat="server" 
                                                          ControlToValidate="txtFullName" 
                                                          ErrorMessage="Full name is required." 
                                                          ForeColor="#ff6b6b" Display="Dynamic" />
                            </div>

                            <!-- Username Field -->
                            <div class="form-group">
                                <label for="<%= txtUsername.ClientID %>">Username <span class="required">*</span></label>
                                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" 
                                            placeholder="Enter username" required="true" MaxLength="50"></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvUsername" runat="server" 
                                                          ControlToValidate="txtUsername" 
                                                          ErrorMessage="Username is required." 
                                                          ForeColor="#ff6b6b" Display="Dynamic" />
                            </div>

                            <!-- Password Section -->
                            <div class="password-section">
                                <h4>Change Password (Optional)</h4>
                                <p>Leave password fields empty if you don't want to change your password.</p>
                                
                                <div class="form-row">
                                    <div class="form-group">
                                        <label for="<%= txtNewPassword.ClientID %>">New Password</label>
                                        <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" 
                                                    CssClass="form-control" placeholder="Enter new password" MaxLength="100"></asp:TextBox>
                                    </div>
                                    
                                    <div class="form-group">
                                        <label for="<%= txtConfirmPassword.ClientID %>">Confirm New Password</label>
                                        <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" 
                                                    CssClass="form-control" placeholder="Confirm new password" MaxLength="100"></asp:TextBox>
                                    </div>
                                </div>
                                
                                <asp:CompareValidator ID="cvPassword" runat="server" 
                                                    ControlToValidate="txtConfirmPassword" 
                                                    ControlToCompare="txtNewPassword" 
                                                    ErrorMessage="Passwords do not match." 
                                                    ForeColor="#ff6b6b" Display="Dynamic" />
                            </div>
                        </div>
                    </div>

                    <!-- Action Buttons -->
                    <div class="button-group">
                        <asp:Button ID="btnSave" runat="server" Text="Save Changes" 
                                   CssClass="btn btn-save" OnClick="btnSave_Click" />
                        <asp:Button ID="btnCancel" runat="server" Text="Cancel" 
                                   CssClass="btn btn-cancel" OnClick="btnCancel_Click" CausesValidation="false" />
                    </div>
                </div>
            </div>
        </div>
    </form>


    <script type="text/javascript">
        // File input display
        document.addEventListener('DOMContentLoaded', function() {
            const fileInput = document.getElementById('<%= fileProfilePicture.ClientID %>');
            const fileLabel = document.querySelector('.file-input-label');
            
            if (fileInput && fileLabel) {
                fileInput.addEventListener('change', function() {
                    if (this.files && this.files.length > 0) {
                        fileLabel.textContent = this.files[0].name;
                    } else {
                        fileLabel.textContent = 'Choose File';
                    }
                });
            }
        });

        // Form validation enhancement
        function validateForm() {
            const newPassword = document.getElementById('<%= txtNewPassword.ClientID %>').value;
            const confirmPassword = document.getElementById('<%= txtConfirmPassword.ClientID %>').value;
            
            if (newPassword !== '' || confirmPassword !== '') {
                if (newPassword !== confirmPassword) {
                    alert('Passwords do not match!');
                    return false;
                }
                if (newPassword.length < 6) {
                    alert('Password must be at least 6 characters long!');
                    return false;
                }
            }
            return true;
        }

        // Add validation to save button
        document.addEventListener('DOMContentLoaded', function() {
            const saveBtn = document.getElementById('<%= btnSave.ClientID %>');
            if (saveBtn) {
                saveBtn.addEventListener('click', function (e) {
                    if (!validateForm()) {
                        e.preventDefault();
                        return false;
                    }
                });
            }
        });
    </script>
</body>
</html>