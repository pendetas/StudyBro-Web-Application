<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ForumPostDetails.aspx.cs" Inherits="Lecture_Student_Update.ForumPostDetails" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Post Details - StudyBro Forum</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #4ECDC4 0%, #2AB5AA 100%);
            min-height: 100vh;
            padding: 20px;
        }

        .container {
            max-width: 900px;
            margin: 0 auto;
            background: white;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 20px 40px rgba(0,0,0,0.1);
            min-height: calc(100vh - 40px);
        }

        .content-header {
            background: linear-gradient(135deg, #4ECDC4, #2AB5AA);
            color: white;
            padding: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .content-header h1 {
            font-size: 2rem;
            font-weight: 600;
        }

        .btn-secondary {
            background: rgba(255,255,255,0.2);
            color: white;
            padding: 12px 20px;
            border-radius: 8px;
            text-decoration: none;
            transition: all 0.3s ease;
            border: 1px solid rgba(255,255,255,0.3);
        }

        .btn-secondary:hover {
            background: rgba(255,255,255,0.3);
            transform: translateY(-2px);
        }

        .main-content {
            padding: 30px;
        }

        .forum-post {
            background: #f8fafc;
            border-radius: 12px;
            padding: 25px;
            margin-bottom: 30px;
            border: 1px solid #e2e8f0;
        }

        .post-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 20px;
        }

        .post-info {
            display: flex;
            gap: 15px;
            flex: 1;
        }

        .poster-avatar {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            overflow: hidden;
            border: 3px solid #e2e8f0;
            background: #f3f4f6;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .poster-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .poster-avatar i {
            font-size: 24px;
            color: #9ca3af;
        }

        .post-meta h3 {
            color: #1e293b;
            font-size: 1.5rem;
            margin-bottom: 8px;
        }

        .post-meta-details {
            display: flex;
            gap: 20px;
            color: #64748b;
            font-size: 0.9rem;
        }

        .post-meta-details span {
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .post-content {
            margin: 20px 0;
            line-height: 1.6;
            color: #334155;
        }

        .post-image {
            margin: 15px 0;
        }

        .post-image img {
            max-width: 100%;
            height: auto;
            border-radius: 8px;
            margin: 5px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            cursor: pointer;
            transition: transform 0.3s ease;
        }

        .post-image img:hover {
            transform: scale(1.05);
        }

        .post-actions {
            display: flex;
            gap: 15px;
            margin: 20px 0;
        }

        .btn-like, .btn-edit {
            padding: 10px 20px;
            border: none;
            border-radius: 25px;
            cursor: pointer;
            font-weight: 500;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .btn-like {
            background: #3b82f6;
            color: white;
        }

        .btn-like:hover {
            background: #2563eb;
            transform: translateY(-2px);
        }

        .btn-like.liked {
            background: #ef4444;
        }

        .btn-edit {
            background: #10b981;
            color: white;
        }

        .btn-edit:hover {
            background: #059669;
        }

        .post-stats {
            display: flex;
            gap: 30px;
            padding: 15px 0;
            border-top: 1px solid #e2e8f0;
        }

        .post-stat {
            display: flex;
            align-items: center;
            gap: 8px;
            color: #64748b;
        }

        /* Image Management Section */
        .image-management {
            background: white;
            border-radius: 12px;
            padding: 25px;
            margin-bottom: 30px;
            border: 1px solid #e2e8f0;
            box-shadow: 0 4px 6px rgba(0,0,0,0.05);
        }

        .image-management h3 {
            color: #1e293b;
            font-size: 1.3rem;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .upload-section {
            background: #f8fafc;
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 25px;
            border: 2px dashed #cbd5e1;
        }

        .current-images-grid {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 20px;
        }

        .image-item {
            background: white;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 15px;
            text-align: center;
            position: relative;
            transition: all 0.3s ease;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }

        .image-item:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        }

        .image-item img {
            max-width: 120px;
            max-height: 120px;
            object-fit: cover;
            border-radius: 6px;
            cursor: pointer;
            margin-bottom: 10px;
        }

        .image-item-name {
            font-size: 12px;
            color: #64748b;
            margin-bottom: 10px;
            word-break: break-word;
            max-width: 120px;
        }

        .btn-delete-image {
            background: #ef4444;
            color: white;
            border: none;
            padding: 6px 12px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 12px;
            transition: all 0.3s ease;
        }

        .btn-delete-image:hover {
            background: #dc2626;
            transform: translateY(-1px);
        }

        .btn-upload {
            background: linear-gradient(135deg, #8b5cf6, #7c3aed);
            color: white;
            padding: 12px 25px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 500;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .btn-upload:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(139, 92, 246, 0.3);
        }

        /* Comments Section */
        .comments-section {
            background: white;
            border-radius: 12px;
            padding: 25px;
            border: 1px solid #e2e8f0;
        }

        .comments-header {
            margin-bottom: 25px;
            padding-bottom: 15px;
            border-bottom: 2px solid #e2e8f0;
        }

        .comments-header h3 {
            color: #1e293b;
            font-size: 1.3rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .comment-form {
            background: #f8fafc;
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 25px;
        }

        .form-group {
            margin-bottom: 15px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #374151;
            font-weight: 500;
        }

        .form-control {
            width: 100%;
            padding: 12px;
            border: 2px solid #e5e7eb;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s ease;
            resize: vertical;
        }

        .form-control:focus {
            outline: none;
            border-color: #3b82f6;
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
        }

        .btn-submit {
            background: linear-gradient(135deg, #4ECDC4, #2AB5AA);
            color: white;
            padding: 12px 25px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .btn-submit:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(78, 205, 196, 0.3);
        }

        .comments-list {
            max-height: 600px;
            overflow-y: auto;
        }

        .comment-item {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 15px;
            transition: all 0.3s ease;
        }

        .comment-item:hover {
            transform: translateX(5px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        .comment-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
        }

        .comment-author {
            font-weight: 600;
            color: #1e293b;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .comment-author-avatar {
            width: 30px;
            height: 30px;
            border-radius: 50%;
            overflow: hidden;
            background: #f3f4f6;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 2px solid #e2e8f0;
        }

        .comment-author-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .comment-author-avatar i {
            font-size: 12px;
            color: #9ca3af;
        }

        .comment-date {
            color: #64748b;
            font-size: 0.85rem;
        }

        .comment-content {
            color: #374151;
            line-height: 1.5;
            margin-bottom: 15px;
        }

        .comment-actions {
            display: flex;
            gap: 10px;
        }

        .btn-delete, .btn-edit-comment {
            padding: 6px 12px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 0.85rem;
            transition: all 0.3s ease;
        }

        .btn-delete {
            background: #ef4444;
            color: white;
        }

        .btn-delete:hover {
            background: #dc2626;
        }

        .btn-edit-comment {
            background: #f59e0b;
            color: white;
        }

        .btn-edit-comment:hover {
            background: #d97706;
        }

        .no-comments, .no-images {
            text-align: center;
            color: #9ca3af;
            font-style: italic;
            padding: 40px;
            background: #f9fafb;
            border-radius: 8px;
        }

        .alert {
            padding: 20px;
            border-radius: 8px;
            margin: 20px 0;
        }

        .alert-danger {
            background: #fee2e2;
            border: 1px solid #fecaca;
            color: #dc2626;
        }

        .alert-success {
            background: #dcfce7;
            border: 1px solid #bbf7d0;
            color: #16a34a;
        }

        /* Edit Mode Styles */
        .edit-form {
            background: #f8fafc;
            padding: 25px;
            border-radius: 12px;
            margin: 20px 0;
            border: 2px solid #e2e8f0;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            animation: slideDown 0.3s ease-out;
        }

        .edit-form .form-group {
            margin-bottom: 20px;
        }

        .edit-form label {
            display: block;
            margin-bottom: 8px;
            color: #374151;
            font-weight: 500;
            font-size: 0.95rem;
        }

        .edit-form .form-control {
            width: 100%;
            padding: 12px;
            border: 2px solid #e5e7eb;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s ease;
            background: white;
        }

        .edit-form .form-control:focus {
            outline: none;
            border-color: #3b82f6;
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
        }

        .edit-form select.form-control {
            appearance: none;
            background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
            background-repeat: no-repeat;
            background-position: right 1rem center;
            background-size: 1em;
            padding-right: 2.5rem;
        }

        .edit-actions {
            display: flex;
            gap: 10px;
            margin-top: 15px;
        }

        .btn-save {
            background: linear-gradient(135deg, #10b981, #059669);
            color: white;
            padding: 8px 16px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            font-size: 14px;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .btn-save:hover {
            transform: translateY(-1px);
            box-shadow: 0 3px 8px rgba(16, 185, 129, 0.2);
        }

        .btn-cancel {
            background: linear-gradient(135deg, #6b7280, #4b5563);
            color: white;
            padding: 8px 16px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            font-size: 14px;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .btn-cancel:hover {
            transform: translateY(-1px);
            box-shadow: 0 3px 8px rgba(107, 114, 128, 0.2);
        }

        /* Validation Messages */
        .validation-error {
            color: #dc2626;
            font-size: 0.875rem;
            margin-top: 4px;
            display: block;
        }

        /* Edit Mode Animation */
        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* Image Modal */
        .image-modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.8);
            backdrop-filter: blur(5px);
        }

        .image-modal-content {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            max-width: 90%;
            max-height: 90%;
        }

        .image-modal img {
            width: 100%;
            height: 100%;
            object-fit: contain;
            border-radius: 8px;
        }

        .image-modal-close {
            position: absolute;
            top: 15px;
            right: 35px;
            color: #fff;
            font-size: 40px;
            font-weight: bold;
            cursor: pointer;
        }

        .image-modal-close:hover {
            opacity: 0.7;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .container {
                margin: 10px;
                border-radius: 10px;
                min-height: calc(100vh - 20px);
            }

            .content-header {
                padding: 20px;
                flex-direction: column;
                gap: 15px;
                text-align: center;
            }

            .main-content {
                padding: 20px;
            }

            .post-header {
                flex-direction: column;
                gap: 15px;
            }

            .post-meta-details {
                flex-direction: column;
                gap: 8px;
            }

            .post-actions {
                flex-direction: column;
            }

            .comment-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 5px;
            }

            .edit-form {
                padding: 20px;
            }

            .edit-actions {
                flex-direction: row;
                gap: 8px;
                flex-wrap: wrap;
            }

            .btn-save, .btn-cancel {
                flex: 0 0 auto;
                min-width: 120px;
            }

            .current-images-grid {
                justify-content: center;
            }
            .btn-refresh {
    background: linear-gradient(135deg, #8b5cf6, #7c3aed);
    color: white;
    padding: 10px 20px;
    border: none;
    border-radius: 25px;
    cursor: pointer;
    font-weight: 500;
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    gap: 8px;
}

.btn-refresh:hover {
    background: linear-gradient(135deg, #7c3aed, #6d28d9);
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(139, 92, 246, 0.3);
}
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePartialRendering="true"></asp:ScriptManager>
        
        <div class="container">
<div class="content-header">
    <h1>📝 Post Details</h1>
    <div style="display: flex; gap: 10px;">
        <asp:Button ID="btnRefresh" runat="server" Text="🔄 Refresh" 
            CssClass="btn-secondary" OnClick="btnRefresh_Click" 
            style="border: none; display: inline-flex; align-items: center; gap: 8px;" />
        <asp:LinkButton ID="lnkBack" runat="server" Text="← Back to Forum" 
            OnClick="lnkBack_Click" CssClass="btn-secondary"></asp:LinkButton>
    </div>
</div>
            
<!-- Main Content Section - Replace the existing main-content div in your ASPX -->
<div class="main-content">
    <!-- Success/Error Messages -->
    <asp:UpdatePanel ID="UpdatePanelMessages" runat="server" UpdateMode="Always">
        <ContentTemplate>
            <asp:Panel ID="pnlMessage" runat="server" Visible="false">
                <div class="alert alert-success">
                    <asp:Label ID="lblMessage" runat="server"></asp:Label>
                </div>
            </asp:Panel>
        </ContentTemplate>
    </asp:UpdatePanel>
    
    <!-- Main Content UpdatePanel -->
    <asp:UpdatePanel ID="UpdatePanelMain" runat="server" UpdateMode="Conditional">
        <ContentTemplate>
            <!-- Post Details Content -->
            <asp:Panel ID="pnlPostDetails" runat="server">
                <div class="forum-post">
                    <div class="post-header">
                        <div class="post-info">
                            <div class="post-meta">
                                <h3><asp:Label ID="lblTitle" runat="server"></asp:Label></h3>
                                <div class="post-meta-details">
                                    <span><i class="fas fa-user"></i> <asp:Label ID="lblUsername" runat="server"></asp:Label></span>
                                    <span><i class="fas fa-tag"></i> <asp:Label ID="lblCategory" runat="server"></asp:Label></span>
                                    <span><i class="far fa-clock"></i> <asp:Label ID="lblPostDate" runat="server"></asp:Label></span>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <!-- View Mode Panel -->
                    <asp:Panel ID="pnlViewMode" runat="server">
                        <div class="post-content">
                            <asp:Label ID="lblContent" runat="server"></asp:Label>
                            <div class="post-image" id="postImages" runat="server">
                                <!-- Images will be loaded via code-behind -->
                            </div>
                        </div>
                    </asp:Panel>

                    <!-- Edit Mode Panel -->
                    <asp:Panel ID="pnlEditMode" runat="server" CssClass="edit-form" Visible="false">
                        <div class="form-group">
                            <label for="txtEditTitle">Title:</label>
                            <asp:TextBox ID="txtEditTitle" runat="server" CssClass="form-control" MaxLength="200" />
                            <asp:RequiredFieldValidator ID="rfvEditTitle" runat="server" 
                                ControlToValidate="txtEditTitle"
                                ErrorMessage="Title is required"
                                Display="Dynamic"
                                ForeColor="Red"
                                ValidationGroup="EditPostGroup">
                            </asp:RequiredFieldValidator>
                        </div>

                        <div class="form-group">
                            <label for="txtEditContent">Content:</label>
                            <asp:TextBox ID="txtEditContent" runat="server" 
                                CssClass="form-control" 
                                TextMode="MultiLine" 
                                Rows="8">
                            </asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvEditContent" runat="server" 
                                ControlToValidate="txtEditContent"
                                ErrorMessage="Content is required"
                                Display="Dynamic"
                                ForeColor="Red"
                                ValidationGroup="EditPostGroup">
                            </asp:RequiredFieldValidator>
                        </div>

                        <div class="form-group">
                            <label for="ddlEditCategory">Category:</label>
                            <asp:DropDownList ID="ddlEditCategory" runat="server" CssClass="form-control">
                                <asp:ListItem Text="Select Category" Value="" />
                                <asp:ListItem Text="Programming" Value="programming" />
                                <asp:ListItem Text="Database" Value="database" />
                                <asp:ListItem Text="Web Development" Value="webdev" />
                                <asp:ListItem Text="Questions" Value="questions" />
                                <asp:ListItem Text="General Discussion" Value="general" />
                                <asp:ListItem Text="Tips & Tricks" Value="tips" />
                                <asp:ListItem Text="Other" Value="other" />
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator ID="rfvCategory" runat="server"
                                ControlToValidate="ddlEditCategory"
                                InitialValue=""
                                ErrorMessage="Please select a category"
                                Display="Dynamic"
                                ForeColor="Red"
                                ValidationGroup="EditPostGroup">
                            </asp:RequiredFieldValidator>
                        </div>

                        <div class="edit-actions">
                            <asp:Button ID="btnSaveEdit" runat="server" 
                                Text="💾 Save" 
                                CssClass="btn-save" 
                                OnClick="btnSaveEdit_Click"
                                ValidationGroup="EditPostGroup" />
                            
                            <asp:Button ID="btnCancelEdit" runat="server" 
                                Text="❌ Cancel" 
                                CssClass="btn-cancel" 
                                OnClick="btnCancelEdit_Click" 
                                CausesValidation="false" />
                        </div>
                    </asp:Panel>
                    
                    <!-- Like and Edit Actions -->
                    <div class="post-actions">
                        <asp:Button ID="btnLike" runat="server" CssClass="btn-like" OnClick="btnLike_Click" />
                        <asp:Button ID="btnEdit" runat="server" Text="✏ Edit Post" CssClass="btn-edit" 
                            OnClick="btnEdit_Click" Visible="false" />
                        
                    </div>
                    
                    <div class="post-stats">
                        <div class="post-stat">
                            <i class="far fa-thumbs-up"></i>
                            <span><asp:Label ID="lblLikes" runat="server"></asp:Label> Likes</span>
                        </div>
                        <div class="post-stat">
                            <i class="far fa-comment"></i>
                            <span><asp:Label ID="lblComments" runat="server"></asp:Label> Comments</span>
                        </div>
                    </div>
                </div>

                <!-- Image Management Section (Only visible to post owner) -->
                <asp:Panel ID="pnlImageManagement" runat="server" CssClass="image-management" Visible="false">
                    <h3><i class="fas fa-images"></i> Manage Post Images</h3>
                    
                    <!-- Upload New Images Section -->
                    <div class="upload-section">
                        <div class="form-group">
                            <label for="fuPostImages">Upload New Images:</label>
                            <asp:FileUpload ID="fuPostImages" runat="server" 
                                AllowMultiple="true" 
                                CssClass="form-control" 
                                accept="image/*" />
                            <small style="color: #666; margin-top: 5px; display: block;">
                                Select multiple images (JPG, PNG, GIF, BMP). Max 2MB per file.
                            </small>
                        </div>
                        <asp:Button ID="btnUploadImages" runat="server" 
                            Text="📤 Upload Images" 
                            CssClass="btn-upload"
                            OnClick="btnUploadImages_Click" />
                    </div>

                    <!-- Current Images Grid -->
                    <asp:Label ID="lblNoImages" runat="server" 
                        Text="No images uploaded yet. Upload some images to get started! 📸" 
                        CssClass="no-images" Visible="false"></asp:Label>
                    
                    <div class="current-images-grid">
                        <asp:Repeater ID="rptImageManagement" runat="server" OnItemCommand="rptImageManagement_ItemCommand">
                            <ItemTemplate>
                                <div class="image-item">
                                    <%# GetImageThumbnail(Eval("ImagePath"), Eval("ImageName").ToString()) %>
                                    <div class="image-item-name"><%# Eval("ImageName") %></div>
                                    <asp:Button ID="btnDeleteImage" runat="server" 
                                        Text="🗑 Delete" 
                                        CssClass="btn-delete-image" 
                                        CommandName="DeleteImage" 
                                        CommandArgument='<%# Eval("ImageID") %>'
                                        OnClientClick="return confirm('Are you sure you want to delete this image?');" />
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </asp:Panel>
                        
                <!-- Comments Section -->
                <div class="comments-section">
                    <div class="comments-header">
                        <h3>💬 Comments</h3>
                    </div>
                    
                    <!-- Add Comment Form -->
                    <div class="comment-form">
                        <div class="form-group">
                            <label for="txtNewComment">Add a Comment:</label>
                            <asp:TextBox ID="txtNewComment" runat="server" CssClass="form-control" 
                                TextMode="MultiLine" Rows="4" placeholder="Share your thoughts..."></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvComment" runat="server" 
                                ControlToValidate="txtNewComment" 
                                ErrorMessage="Please enter a comment" 
                                ForeColor="Red" 
                                Display="Dynamic"
                                ValidationGroup="CommentGroup">
                            </asp:RequiredFieldValidator>
                        </div>
                        <asp:Button ID="btnAddComment" runat="server" Text="💬 Post Comment" 
                            CssClass="btn-submit" OnClick="btnAddComment_Click" ValidationGroup="CommentGroup" />
                    </div>
                    
                    <!-- Comments List -->
                    <div class="comments-list">
                        <asp:Label ID="lblNoComments" runat="server" 
                            Text="No comments yet. Be the first to comment! 🚀" 
                            CssClass="no-comments" Visible="false"></asp:Label>
                        
                        <asp:Repeater ID="rptComments" runat="server" OnItemCommand="rptComments_ItemCommand">
                            <ItemTemplate>
                                <div class="comment-item" id='comment_<%# Eval("CommentID") %>'>
                                    <div class="comment-header">
                                        <div class="comment-author">
                                            <div class="comment-author-avatar">
                                                <%# GetCommentAuthorAvatar(Eval("profilePicture"), Eval("Username").ToString()) %>
                                            </div>
                                            <span><%# Eval("Username") %></span>
                                        </div>
                                        <span class="comment-date">🕒 <%# Convert.ToDateTime(Eval("CommentDate")).ToString("MMM dd, yyyy HH:mm") %></span>
                                    </div>
                                    
                                    <!-- Normal Comment Display -->
                                    <div class="comment-content" id='content_<%# Eval("CommentID") %>'>
                                        <%# Eval("Content") %>
                                    </div>
                                    
                                    <!-- Edit Comment Form (Hidden by default) -->
                                    <div class="edit-form" id='edit_<%# Eval("CommentID") %>' style="display: none;">
                                        <asp:TextBox ID="txtEditComment" runat="server" CssClass="form-control" 
                                            TextMode="MultiLine" Rows="3" Text='<%# Eval("Content") %>'></asp:TextBox>
                                        <div class="edit-actions" style="margin-top: 10px;">
                                            <asp:Button ID="btnSaveEdit" runat="server" Text="💾 Save" CssClass="btn-save"
                                                CommandName="SaveEdit" CommandArgument='<%# Eval("CommentID") %>' />
                                            <asp:Button ID="btnCancelEdit" runat="server" Text="❌ Cancel" CssClass="btn-cancel"
                                                CommandName="CancelEdit" CommandArgument='<%# Eval("CommentID") %>' />
                                        </div>
                                    </div>
                                    
                                    <!-- Comment Actions -->
                                    <div class="comment-actions">
                                        <asp:Button ID="btnEditComment" runat="server" 
                                            Text="✏ Edit" 
                                            CssClass="btn-edit-comment" 
                                            CommandName="Edit" 
                                            CommandArgument='<%# Eval("CommentID") %>'
                                            Visible='<%# Session["userId"] != null && Session["userId"].ToString() == Eval("UserID").ToString() %>' />
                                        
                                        <asp:Button ID="btnDeleteComment" runat="server" 
                                            Text="🗑 Delete" 
                                            CssClass="btn-delete" 
                                            CommandName="Delete" 
                                            CommandArgument='<%# Eval("CommentID") %>'
                                            Visible='<%# Session["userId"] != null && Session["userId"].ToString() == Eval("UserID").ToString() %>'
                                            OnClientClick="return confirm('Are you sure you want to delete this comment?');" />
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>
            </asp:Panel>
            
            <!-- Error Panel -->
            <asp:Panel ID="pnlError" runat="server" Visible="false">
                <div class="alert alert-danger">
                    <h4>❌ Post Not Found</h4>
                    <p>The requested post could not be found or may have been deleted.</p>
                </div>
            </asp:Panel>
        </ContentTemplate>
        <Triggers>
            <asp:AsyncPostBackTrigger ControlID="btnEdit" EventName="Click" />
            <asp:AsyncPostBackTrigger ControlID="btnSaveEdit" EventName="Click" />
            <asp:AsyncPostBackTrigger ControlID="btnCancelEdit" EventName="Click" />
            <asp:AsyncPostBackTrigger ControlID="btnLike" EventName="Click" />
            <asp:AsyncPostBackTrigger ControlID="btnRefresh" EventName="Click" />
            <asp:AsyncPostBackTrigger ControlID="btnAddComment" EventName="Click" />
            <asp:AsyncPostBackTrigger ControlID="rptComments" EventName="ItemCommand" />
            <asp:AsyncPostBackTrigger ControlID="rptImageManagement" EventName="ItemCommand" />
            <asp:PostBackTrigger ControlID="btnUploadImages" />
        </Triggers>
    </asp:UpdatePanel>
</div>
        
        <!-- Image Modal -->
        <div id="imageModal" class="image-modal">
            <span class="image-modal-close">&times;</span>
            <div class="image-modal-content">
                <img id="modalImage" src="" alt="Image Preview" />
            </div>
        </div>
        
        <!-- JavaScript for Modal and Edit Toggle -->
        <script type="text/javascript">
            // Image Modal Functions
            function openImageModal(imageSrc) {
                var modal = document.getElementById('imageModal');
                var modalImg = document.getElementById('modalImage');
                modal.style.display = 'block';
                modalImg.src = imageSrc;
            }

            function closeImageModal() {
                var modal = document.getElementById('imageModal');
                modal.style.display = 'none';
            }

            // Comment Edit Toggle
            function toggleEdit(commentId) {
                var contentDiv = document.getElementById('content_' + commentId);
                var editDiv = document.getElementById('edit_' + commentId);

                if (contentDiv && editDiv) {
                    if (editDiv.style.display === 'none') {
                        contentDiv.style.display = 'none';
                        editDiv.style.display = 'block';
                    } else {
                        contentDiv.style.display = 'block';
                        editDiv.style.display = 'none';
                    }
                }
            }

            // Event Listeners
            document.addEventListener('DOMContentLoaded', function () {
                // Close modal when clicking on close button
                var closeBtn = document.querySelector('.image-modal-close');
                if (closeBtn) {
                    closeBtn.onclick = closeImageModal;
                }

                // Close modal when clicking outside the image
                var modal = document.getElementById('imageModal');
                if (modal) {
                    modal.onclick = function (event) {
                        if (event.target == modal) {
                            closeImageModal();
                        }
                    }
                }

                // Close modal with Escape key
                document.addEventListener('keydown', function (event) {
                    if (event.key === 'Escape') {
                        closeImageModal();
                    }
                });
            });
        </script>
    </form>
</body>
</html>