<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Admin - CourseManagement.aspx.cs" Inherits="Lecture_Student_Update.Admin___CourseManagement" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Manage Course - StudyBro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />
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
    color: var(--light);
    text-decoration: none;
}

.btn-logout i {
    margin-right: 8px;
}
        
        /* Content Area */
        .content {
            flex: 1;
            margin-left: 280px;
            padding: 30px;
            background: transparent;
        }
        
        /* Main Card */
        .main-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 12px;
            box-shadow: var(--shadow);
            border: 1px solid rgba(255, 255, 255, 0.3);
            overflow: hidden;
        }
        
        .card-header-custom {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 25px 30px;
            border: none;
        }
        
        .card-header-custom h4 {
            font-size: 24px;
            font-weight: 600;
            display: flex;
            align-items: center;
            margin: 0;
        }
        
        .card-header-custom h4 i {
            margin-right: 12px;
            font-size: 22px;
        }
        
        .card-body-custom {
            padding: 30px;
        }
        
        .form-section, .search-section {
            background: rgba(78, 205, 196, 0.05);
            border-radius: 12px;
            padding: 30px;
            margin-bottom: 30px;
            border: 1px solid rgba(78, 205, 196, 0.1);
        }
        
        .section-title {
            color: var(--secondary);
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
        }
        
        .section-title i {
            margin-right: 10px;
            color: var(--primary);
        }
        
        .form-label {
            font-weight: 600;
            color: var(--secondary);
            margin-bottom: 8px;
            display: flex;
            align-items: center;
        }
        
        .form-label i {
            margin-right: 8px;
            color: var(--primary);
        }
        
        .form-control, .form-select {
            border: 2px solid rgba(78, 205, 196, 0.2);
            border-radius: 8px;
            padding: 12px 15px;
            font-size: 15px;
            transition: all 0.3s ease;
            background: rgba(255, 255, 255, 0.8);
        }
        
        .form-control:focus, .form-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 0.2rem rgba(78, 205, 196, 0.25);
            background: white;
            outline: none;
        }
        
        .btn-create {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            border: none;
            border-radius: 8px;
            color: white;
            padding: 15px 30px;
            font-size: 16px;
            font-weight: 600;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        
        .btn-create:hover {
            background: linear-gradient(135deg, var(--primary-dark) 0%, #3a9e99 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 25px rgba(78, 205, 196, 0.3);
            color: white;
        }
        
        .table-container {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            margin-top: 20px;
        }
        
        .table {
            margin-bottom: 0;
        }
        
        .table thead th {
            background: linear-gradient(135deg, #333333 0%, #495057 100%);
            color: white;
            border: none;
            padding: 15px 12px;
            font-weight: 600;
            text-transform: uppercase;
            font-size: 12px;
            letter-spacing: 0.5px;
        }
        
        .table tbody td {
            padding: 16px 12px;
            border-bottom: 1px solid rgba(0,0,0,0.05);
            vertical-align: middle;
        }
        
        .table tbody tr:hover {
            background-color: rgba(78, 205, 196, 0.05);
        }
        
        .badge-course {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .empty-state i {
            font-size: 48px;
            margin-bottom: 20px;
            opacity: 0.5;
        }
        
        .empty-state h5 {
            margin-bottom: 10px;
            color: var(--text-dark);
        }
        
        .modal-content {
            border-radius: 12px;
            border: none;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }
        
        .danger-icon {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            background: rgba(220, 53, 69, 0.1);
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px;
        }
        
        .danger-icon i {
            font-size: 32px;
            color: var(--danger);
        }
        
        .course-details {
            background: rgba(0,0,0,0.05);
            border: 1px solid rgba(0,0,0,0.1);
            text-align: left;
        }

        .text-danger {
            font-size: 13px;
            margin-top: 5px;
        }
        @media (max-width: 768px) {
            .sidebar {
                width: 250px;
                transform: translateX(-100%);
                transition: transform 0.3s;
            }

            .main-content {
                margin-left: 0;
            }

            .brand-container {
                padding: 15px 5px;
            }

            .brand-subtitle, .welcome-text, .username-text, .menu-label, .menu-item span {
                display: none;
            }

            .profile-image {
                width: 40px;
                height: 40px;
                margin-bottom: 10px;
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
                padding: 20px;
            }

            .forum-actions {
                flex-direction: column;
                align-items: stretch;
            }

            .search-box {
                max-width: 100%;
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
            <a href="Admin - CourseManagement.aspx" class="menu-item active">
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
            
            <div class="content">
                <div class="main-card">
                    <div class="card-header-custom">
                        <h4>
                            <i class="fas fa-graduation-cap"></i>Course Management System
                        </h4>
                    </div>
                    <div class="card-body-custom">
                        <div class="form-section">
                            <div class="section-title">
                                <i class="fas fa-plus-circle"></i>Create New Course
                            </div>
                            
                            <div class="row mb-4">
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label for="ddlCourseTitle" class="form-label">
                                            <i class="fas fa-book"></i>Course Title
                                        </label>
                                        <asp:DropDownList ID="ddlCourseTitle" runat="server" CssClass="form-select">
                                            <asp:ListItem Text="-- Select Course --" Value="" />
                                            <asp:ListItem Text="Programming" Value="Programming" />
                                            <asp:ListItem Text="Web Development" Value="Web Development" />
                                            <asp:ListItem Text="DataBase (SQL)" Value="DataBase (SQL)" />
                                        </asp:DropDownList>
                                        <asp:RequiredFieldValidator ID="rfvCourseTitle" runat="server" 
                                            ControlToValidate="ddlCourseTitle" 
                                            ErrorMessage="Please select a course" 
                                            CssClass="text-danger small" 
                                            Display="Dynamic" 
                                            ValidationGroup="CreateCourse" />
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label for="ddlLecturer" class="form-label">
                                            <i class="fas fa-user-tie"></i>Select Lecturer
                                        </label>
                                        <asp:DropDownList ID="ddlLecturer" runat="server" CssClass="form-select">
                                            <asp:ListItem Text="-- Select Lecturer --" Value="" />
                                        </asp:DropDownList>
                                        <asp:RequiredFieldValidator ID="rfvLecturer" runat="server" 
                                            ControlToValidate="ddlLecturer" 
                                            ErrorMessage="Please select a lecturer" 
                                            CssClass="text-danger small" 
                                            Display="Dynamic" 
                                            ValidationGroup="CreateCourse" />
                                    </div>
                                </div>
                            </div>
                            
                            <div class="row mb-4">
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label for="fuThumbnail" class="form-label">
                                            <i class="fas fa-image"></i>Course Thumbnail
                                        </label>
                                        <asp:FileUpload ID="fuThumbnail" runat="server" CssClass="form-control" 
                                            accept="image/*" />
                                        <small class="text-muted">Only image files are allowed (JPG, PNG, GIF, etc.)</small>
                                        <asp:CustomValidator ID="cvThumbnail" runat="server" 
                                            ControlToValidate="fuThumbnail"
                                            ErrorMessage="Please select a valid image file" 
                                            CssClass="text-danger small" 
                                            Display="Dynamic" 
                                            ValidationGroup="CreateCourse"
                                            OnServerValidate="cvThumbnail_ServerValidate" />
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3" id="thumbnailPreview" style="display: none;">
                                        <label class="form-label">
                                            <i class="fas fa-eye"></i>Preview
                                        </label>
                                        <div class="border rounded p-2">
                                            <img id="imgPreview" src="" alt="Thumbnail Preview" style="max-width: 200px; max-height: 150px;" />
                                        </div>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="row mb-4">
                                <div class="col-12">
                                    <div class="mb-3">
                                        <label for="txtDescription" class="form-label">
                                            <i class="fas fa-align-left"></i>Course Description
                                        </label>
                                        <asp:TextBox ID="txtDescription" runat="server" 
                                            TextMode="MultiLine" 
                                            Rows="4" 
                                            CssClass="form-control" 
                                            placeholder="Enter course description..." />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" 
                                            ControlToValidate="txtDescription" 
                                            ErrorMessage="Please enter course description" 
                                            CssClass="text-danger small" 
                                            Display="Dynamic" 
                                            ValidationGroup="CreateCourse" />
                                    </div>
                                </div>
                            </div>
                            
                            <div class="row">
                                <div class="col-12">
                                    <asp:Button ID="btnCreate" runat="server" 
                                        Text="Create Course" 
                                        CssClass="btn btn-create btn-lg px-4" 
                                        OnClick="btnCreate_Click" 
                                        ValidationGroup="CreateCourse" />
                                    <asp:Label ID="lblMessage" runat="server" CssClass="ms-3" />
                                </div>
                            </div>
                        </div>
                        
                        <div class="search-section">
                            <div class="section-title">
                                <i class="fas fa-search"></i>Search & Filter Courses
                            </div>
                            <div class="row">
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label for="txtSearch" class="form-label">
                                            <i class="fas fa-search"></i>Search Courses
                                        </label>
                                        <asp:TextBox ID="txtSearch" runat="server" 
                                            CssClass="form-control" 
                                            placeholder="Search by course title or lecturer..." 
                                            AutoPostBack="true" 
                                            OnTextChanged="txtSearch_TextChanged" />
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label for="ddlFilterLecturer" class="form-label">
                                            <i class="fas fa-filter"></i>Filter by Lecturer
                                        </label>
                                        <asp:DropDownList ID="ddlFilterLecturer" runat="server" 
                                            CssClass="form-select" 
                                            AutoPostBack="true" 
                                            OnSelectedIndexChanged="ddlFilterLecturer_SelectedIndexChanged">
                                            <asp:ListItem Text="-- All Lecturers --" Value="" />
                                        </asp:DropDownList>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="table-container">
                            <asp:GridView ID="gvCourses" runat="server" 
                                CssClass="table table-hover" 
                                AutoGenerateColumns="false" 
                                EmptyDataText="No courses found." 
                                HeaderStyle-CssClass="table-dark"
                                OnRowCommand="gvCourses_RowCommand">
                                <Columns>
                                    <asp:BoundField DataField="CourseID" HeaderText="ID" ItemStyle-Width="80px" />
                                    <asp:BoundField DataField="Title" HeaderText="Course Title" ItemStyle-CssClass="fw-bold" />
                                    <asp:BoundField DataField="Description" HeaderText="Description" />
                                    <asp:BoundField DataField="FullName" HeaderText="Lecturer" ItemStyle-CssClass="text-primary" />
                                    <asp:TemplateField HeaderText="Thumbnail" ItemStyle-Width="120px">
                                        <ItemTemplate>
                                            <asp:Image ID="imgThumbnail" runat="server" 
                                                ImageUrl='<%# GetThumbnailUrl(Eval("ThumbnailPath")) %>' 
                                                CssClass="img-thumbnail" 
                                                style="max-width: 80px; max-height: 60px;" 
                                                AlternateText="Course Thumbnail" />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Status" ItemStyle-Width="100px">
                                        <ItemTemplate>
                                            <span class="badge bg-success badge-course">Active</span>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Actions" ItemStyle-Width="120px">
                                        <ItemTemplate>
                                            <asp:Button ID="btnDelete" runat="server" 
                                                Text="Delete" 
                                                CssClass="btn btn-danger btn-sm" 
                                                CommandName="DeleteCourse" 
                                                CommandArgument='<%# Eval("CourseID") %>'
                                                OnClientClick="return confirm('⚠️ WARNING: Are you sure you want to delete this course?\n\nThis action cannot be undone. If the course has materials or enrolled students, deletion will be prevented.');" />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                                <EmptyDataTemplate>
                                    <div class="empty-state">
                                        <i class="fas fa-inbox"></i>
                                        <h5>No courses found</h5>
                                        <p>Start by creating your first course above.</p>
                                    </div>
                                </EmptyDataTemplate>
                            </asp:GridView>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.0/js/bootstrap.bundle.min.js"></script>
        <script type="text/javascript">
            // Preview thumbnail when file is selected
            function previewThumbnail(input) {
                if (input.files && input.files[0]) {
                    var reader = new FileReader();
                    reader.onload = function (e) {
                        document.getElementById('imgPreview').src = e.target.result;
                        document.getElementById('thumbnailPreview').style.display = 'block';
                    };
                    reader.readAsDataURL(input.files[0]);
                }
            }

            // Add event listener for file upload
            document.addEventListener('DOMContentLoaded', function () {
                var fileUpload = document.querySelector('[id$="fuThumbnail"]');
                if (fileUpload) {
                    fileUpload.addEventListener('change', function () {
                        previewThumbnail(this);
                    });
                }
            });
        </script>
    </form>
</body>
</html>