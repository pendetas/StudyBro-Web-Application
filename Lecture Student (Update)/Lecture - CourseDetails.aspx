<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Lecture - CourseDetails.aspx.cs" Inherits="Lecture_Student__Update_.Lecture___CourseDetails" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<title>StudyBro - Course Details</title>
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

    /* Refined Content Area */
    .content {
        flex-grow: 1;
        margin-left: 260px;
        padding: 40px 50px;
        background-color: var(--gray);
        transition: margin-left 0.3s ease;
    }

    /* Section Blocks */
    .course-box {
        background-color: var(--light);
        border: 1px solid var(--gray-dark);
        border-radius: 10px;
        padding: 25px 30px;
        margin-bottom: 30px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.05);
    }

    /* Section Titles */
    .section-title {
        font-size: 22px;
        color: var(--secondary);
        font-weight: 600;
        margin-bottom: 20px;
    }

    /* Labels and Inputs */
    .input-group {
        margin-bottom: 20px;
    }

    .input-group label {
        font-weight: 600;
        margin-bottom: 6px;
        display: block;
        color: var(--secondary);
    }

    .form-control {
        width: 100%;
        padding: 10px 14px;
        font-size: 14px;
        border-radius: 6px;
        border: 1px solid #ccc;
        background-color: #fff;
        transition: all 0.3s ease;
    }

    .form-control:focus {
        outline: none;
        border-color: var(--primary);
        box-shadow: 0 0 5px rgba(64,224,208,0.4);
    }

    /* Button */
    .btn-save {
        background-color: var(--primary);
        color: white;
        border: none;
        padding: 10px 20px;
        font-size: 15px;
        font-weight: 600;
        border-radius: 6px;
        cursor: pointer;
        transition: background-color 0.3s ease;
    }

    .btn-save:hover {
        background-color: var(--primary-dark);
    }

    /* Materials Table */
    .materials-table {
        width: 100%;
        border-collapse: collapse;
        margin-top: 15px;
        background-color: white;
        border-radius: 8px;
        overflow: hidden;
    }

    .materials-table th, .materials-table td {
        padding: 14px 16px;
        text-align: left;
        border-bottom: 1px solid #e9ecef;
        font-size: 14px;
        color: #333;
    }

    .materials-table th {
        background-color: var(--gray-dark);
        font-weight: 600;
        color: var(--secondary);
    }

    .materials-table tr:hover {
        background-color: #f1f1f1;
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
            <%-- Sidebar (copied from Dashboard layout) --%>
            <button id="sidebarToggle" type="button" class="sidebar-toggle" onclick="toggleSidebar()">
                    <i class="fas fa-bars"></i>
                    <i class="fas fa-times"></i>
                </button>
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
                    <a href="Lecture - Dashboard.aspx" class="menu-item">
                        <i class="fas fa-home"></i>
                        <span>Dashboard</span>
                    </a>
                    <a href="Lecture - Courses.aspx" class="menu-item active">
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
                
                <asp:Button ID="btnLogout" runat="server" CssClass="btn-logout" Text="Logout" OnClick="btnLogout_Click" />
            </div>

            <%-- Content --%>
            <div class="content">
                <div class="course-box">
                    <h2 class="section-title">Course Information</h2>
                    <p><strong>Title:</strong> <asp:Label ID="lblTitle" runat="server" /></p>
                    <p><strong>Instructor:</strong> <asp:Label ID="lblInstructor" runat="server" /></p>
                    <p><strong>Description:</strong> <asp:Label ID="lblDescription" runat="server" /></p>
                </div>

                <div class="course-box">
                    <h2 class="section-title">Add New Material</h2>
                    
                    <!-- Add error/success message label -->
                    <asp:Label ID="lblMessage" runat="server" CssClass="alert-message" Visible="false"></asp:Label>
                    
                    <div class="input-group">
                        <label for="txtTitle">Title</label>
                        <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator ID="rfvTitle" runat="server" 
                            ControlToValidate="txtTitle" 
                            ErrorMessage="Title is required" 
                            ForeColor="Red" 
                            Display="Dynamic" 
                            CssClass="validation-error" />
                    </div>
                    
                    <div class="input-group">
                        <label for="txtContent">Content</label>
                        <asp:TextBox ID="txtContent" TextMode="MultiLine" Rows="5" runat="server" CssClass="form-control" />
                    </div>
                    
                    <div class="input-group">
                        <label for="txtVideoPath">Video URL (optional)</label>
                        <asp:TextBox ID="txtVideoPath" runat="server" CssClass="form-control" />
                    </div>
                    
                    <div class="input-group">
                        <label for="ddlLessonOrder">Lesson Position</label>
                        <asp:DropDownList ID="ddlLessonOrder" runat="server" CssClass="form-control">
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvLessonOrder" runat="server" 
                            ControlToValidate="ddlLessonOrder" 
                            InitialValue="" 
                            ErrorMessage="Please select a lesson position" 
                            ForeColor="Red" 
                            Display="Dynamic" 
                            CssClass="validation-error" />
                    </div>
                    
                    <!-- Hidden field to store MaterialID during editing -->
                    <asp:HiddenField ID="hfMaterialID" runat="server" />
                    
                    <div class="button-group">
                        <asp:Button ID="btnAddMaterial" runat="server" Text="Add Material" CssClass="btn-save" OnClick="btnAddMaterial_Click" />
                        <asp:Button ID="btnUpdateMaterial" runat="server" Text="Update Material" CssClass="btn-save" 
                            OnClick="btnUpdateMaterial_Click" Visible="false" />
                        <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel" CssClass="btn-cancel" 
                            OnClick="btnCancelEdit_Click" Visible="false" CausesValidation="false" />
                    </div>
                </div>

                <div class="course-box">
                    <h2 class="section-title">Uploaded Materials</h2>
                    <asp:GridView ID="gvMaterials" runat="server" CssClass="materials-table"
                        AutoGenerateColumns="False"
                        DataKeyNames="MaterialID"
                        OnRowEditing="gvMaterials_RowEditing"
                        OnRowUpdating="gvMaterials_RowUpdating"
                        OnRowCancelingEdit="gvMaterials_RowCancelingEdit"
                        OnRowDeleting="gvMaterials_RowDeleting"
                        EmptyDataText="No materials uploaded yet.">

                        <Columns>
                            <asp:TemplateField HeaderText="Title">
                                <ItemTemplate>
                                    <asp:Label ID="lblTitle" runat="server" Text='<%# Eval("Title") %>'></asp:Label>
                                </ItemTemplate>
                                <EditItemTemplate>
                                    <asp:TextBox ID="txtEditTitle" runat="server" Text='<%# Bind("Title") %>' CssClass="form-control"></asp:TextBox>
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Content">
                                <ItemTemplate>
                                    <asp:Label ID="lblContent" runat="server" Text='<%# Eval("Content") %>'></asp:Label>
                                </ItemTemplate>
                                <EditItemTemplate>
                                    <asp:TextBox ID="txtEditContent" runat="server" Text='<%# Bind("Content") %>' 
                                        TextMode="MultiLine" Rows="3" CssClass="form-control"></asp:TextBox>
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Video URL">
                                <ItemTemplate>
                                    <asp:Label ID="lblVideoPath" runat="server" Text='<%# Eval("VideoPath") %>'></asp:Label>
                                </ItemTemplate>
                                <EditItemTemplate>
                                    <asp:TextBox ID="txtEditVideoPath" runat="server" Text='<%# Bind("VideoPath") %>' CssClass="form-control"></asp:TextBox>
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Lesson Order">
                                <ItemTemplate>
                                    <asp:Label ID="lblLessonOrder" runat="server" Text='<%# Eval("LessonOrder") %>'></asp:Label>
                                </ItemTemplate>
                                <EditItemTemplate>
                                    <asp:TextBox ID="txtEditLessonOrder" runat="server" Text='<%# Bind("LessonOrder") %>' 
                                        CssClass="form-control" TextMode="Number" style="width: 80px;"></asp:TextBox>
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:BoundField DataField="CreatedDate" HeaderText="Created Date" 
                                DataFormatString="{0:dd MMM yyyy}" ReadOnly="True" />

                            <asp:CommandField ShowEditButton="True" ShowDeleteButton="True" 
                                EditText="Edit" UpdateText="Update" CancelText="Cancel" DeleteText="Delete" />
                        </Columns>

                        <EmptyDataTemplate>
                            <div class="empty-state">
                                <i class="fas fa-book-open"></i>
                                <p>No course materials have been added yet.</p>
                            </div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </form>
</body>
</html>