<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Student - Forum.aspx.cs" Inherits="Student.Forum" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Forum - StudyBro Student</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet"/>
    <style>
        :root {
            --primary: #40E0D0;
            --primary-dark: #2fc4b5;
            --primary-light: #a0f0ea;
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
            transition: transform 0.3s ease;
        }

        .sidebar.collapsed {
            transform: translateX(-100%);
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
            background-color: var(--light);
            margin-bottom: 15px;
            overflow: hidden;
            display: flex;
            justify-content: center;
            align-items: center;
            border: 3px solid rgba(255, 255, 255, 0.3);
            position: relative;
        }

        /* Default profile icon - only show when no image */
        .profile-image::before {
            content: '\f007';
            font-family: 'Font Awesome 6 Free';
            font-weight: 900;
            font-size: 40px;
            color: #ccc;
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
        }

        /* Hide default icon when has-image class is present */
        .profile-image.has-image::before {
            display: none;
        }

        .profile-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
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
            color: var(--light);
            text-decoration: none;
        }

        .menu-item:hover {
            background-color: rgba(255, 255, 255, 0.1);
            border-left-color: var(--light);
            color: var(--light);
            text-decoration: none;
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

        /* Main Content */
        .main-content {
            margin-left: 260px;
            flex: 1;
            background-color: var(--gray);
            transition: margin-left 0.3s ease;
        }

        .main-content.expanded {
            margin-left: 0;
        }

        .content {
            padding: 60px 30px 30px 30px; /* Top padding to avoid toggle button */
            min-height: 100vh;
        }

        .content-header {
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid var(--gray-light);
        }

        .content-header h1 {
            font-size: 32px;
            font-weight: 700;
            color: var(--text-dark);
            margin-bottom: 8px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .content-header p {
            color: var(--text-muted);
            font-size: 16px;
            font-weight: 400;
        }

        /* Alert Messages */
        .alert-message {
            padding: 15px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
            font-weight: 500;
            display: none;
        }

        .alert-success {
            background-color: rgba(40, 167, 69, 0.1);
            color: var(--success);
            border: 1px solid rgba(40, 167, 69, 0.2);
        }

        .alert-error {
            background-color: rgba(220, 53, 69, 0.1);
            color: var(--danger);
            border: 1px solid rgba(220, 53, 69, 0.2);
        }

        /* Forum Actions */
        .forum-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            gap: 20px;
            position: relative;
            z-index: 10;
        }

        .search-box {
            display: flex;
            align-items: center;
            background: white;
            border-radius: 12px;
            padding: 12px 16px;
            box-shadow: var(--shadow);
            flex: 1;
            max-width: 400px;
            transition: var(--transition);
        }

        .search-box:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 25px rgba(0,0,0,0.15);
        }

        .search-box i {
            color: var(--text-muted);
            margin-right: 10px;
        }

        .search-box input {
            border: none;
            outline: none;
            flex: 1;
            font-size: 14px;
            background: transparent;
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            border: none;
            padding: 12px 24px;
            border-radius: 12px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 8px;
            box-shadow: 0 4px 15px rgba(64, 224, 208, 0.3);
            position: relative;
            z-index: 50;
            pointer-events: auto;
        }

        .btn-primary:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(64, 224, 208, 0.4);
        }

        /* Forum Tabs */
        .forum-tabs {
            display: flex;
            gap: 5px;
            margin-bottom: 30px;
            background: white;
            padding: 8px;
            border-radius: 12px;
            box-shadow: var(--shadow);
        }

        .forum-tab {
            padding: 12px 20px;
            border-radius: 8px;
            cursor: pointer;
            transition: var(--transition);
            font-weight: 500;
            color: var(--text-muted);
            position: relative;
            overflow: hidden;
        }

        .forum-tab::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            transition: var(--transition);
            z-index: -1;
        }

        .forum-tab:hover::before,
        .forum-tab.active::before {
            left: 0;
        }

        .forum-tab:hover,
        .forum-tab.active {
            color: white;
            transform: translateY(-2px);
        }

        /* Forum Posts */
        .forum-posts {
            display: grid;
            gap: 25px;
        }

        .forum-post {
            background: white;
            border-radius: 16px;
            padding: 25px;
            box-shadow: var(--shadow);
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .forum-post::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
        }

        .forum-post:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 40px rgba(0,0,0,0.15);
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
            width: 50px;
            height: 50px;
            border-radius: 50%;
            border: 3px solid var(--gray-light);
            transition: var(--transition);
            position: relative;
            display: flex;
            align-items: center;
            justify-content: center;
            background-color: var(--light);
            overflow: hidden;
        }

        /* Default avatar icon for forum posts */
        .poster-avatar::before {
            content: '\f007';
            font-family: 'Font Awesome 6 Free';
            font-weight: 900;
            font-size: 20px;
            color: #ccc;
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
        }

        /* Hide default icon when has-image class is present */
        .poster-avatar.has-image::before {
            display: none;
        }

        .poster-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            border-radius: 50%;
        }

        .poster-avatar img:hover {
            border-color: var(--primary);
            transform: scale(1.1);
        }

        .post-meta h3 {
            font-size: 20px;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 8px;
            line-height: 1.3;
        }

        .post-meta-details {
            display: flex;
            gap: 15px;
            font-size: 13px;
            color: var(--text-muted);
        }

        .post-meta-details span {
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .post-actions {
            display: flex;
            gap: 10px;
        }

        .post-action-btn {
            width: 36px;
            height: 36px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            transition: var(--transition);
            border: 2px solid var(--gray-light);
            color: var(--text-muted);
        }

        .post-action-btn:hover {
            border-color: var(--primary);
            color: var(--primary);
            transform: scale(1.1);
        }

        .post-content {
            margin: 20px 0;
            color: var(--text-dark);
            line-height: 1.6;
            word-wrap: break-word;
        }

        .post-image {
            margin-top: 15px;
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .post-image img {
            max-width: 150px;
            max-height: 150px;
            border-radius: 8px;
            cursor: pointer;
            transition: var(--transition);
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            object-fit: cover;
        }

        .post-image img:hover {
            transform: scale(1.05);
            box-shadow: 0 8px 25px rgba(0,0,0,0.2);
        }

        .post-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-top: 20px;
            border-top: 1px solid var(--gray-light);
        }

        .post-stats {
            display: flex;
            gap: 20px;
        }

        .post-stat {
            display: flex;
            align-items: center;
            gap: 5px;
            color: var(--text-muted);
            font-size: 14px;
        }

        .btn-card {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            text-decoration: none;
            padding: 8px 16px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 500;
            transition: var(--transition);
        }

        .btn-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(64, 224, 208, 0.3);
        }

        /* Modal Styles */
        .modal-backdrop {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.6);
            backdrop-filter: blur(10px);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 1000;
            animation: fadeIn 0.3s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        .modal {
            background: white;
            border-radius: 16px;
            width: 90%;
            max-width: 600px;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            animation: slideUp 0.3s ease;
        }

        @keyframes slideUp {
            from { 
                opacity: 0;
                transform: translateY(50px);
            }
            to { 
                opacity: 1;
                transform: translateY(0);
            }
        }

        .modal-header {
            padding: 25px;
            border-bottom: 1px solid var(--gray-light);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .modal-header h2 {
            font-size: 24px;
            font-weight: 600;
            color: var(--text-dark);
        }

        .modal-close {
            background: none;
            border: none;
            font-size: 24px;
            cursor: pointer;
            color: var(--text-muted);
            transition: var(--transition);
            width: 36px;
            height: 36px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .modal-close:hover {
            background: var(--gray-light);
            color: var(--text-dark);
        }

        .modal-body {
            padding: 25px;
        }

        .modal-footer {
            padding: 25px;
            border-top: 1px solid var(--gray-light);
            display: flex;
            justify-content: flex-end;
            gap: 15px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            color: var(--text-dark);
        }

        .form-control {
            width: 100%;
            padding: 12px 16px;
            border: 2px solid var(--gray-light);
            border-radius: 8px;
            font-size: 14px;
            transition: var(--transition);
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(64, 224, 208, 0.1);
        }

        .form-control[type="file"] {
            padding: 8px 12px;
        }

        textarea.form-control {
            min-height: 120px;
            resize: vertical;
        }

        .btn-secondary {
            background: var(--gray-light);
            color: var(--text-dark);
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: var(--transition);
        }

        .btn-secondary:hover {
            background: #dee2e6;
        }

        .btn-danger {
            background: linear-gradient(135deg, var(--danger) 0%, #c82333 100%);
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: var(--transition);
        }

        .btn-danger:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(220, 53, 69, 0.3);
        }

        /* File Preview Styles */
        .file-preview-container {
            margin-top: 15px;
            padding: 15px;
            border: 2px dashed var(--gray-light);
            border-radius: 8px;
            background-color: #fafafa;
            display: none;
        }

        .file-preview-container.has-files {
            display: block;
            border-color: var(--primary);
            background-color: rgba(64, 224, 208, 0.05);
        }

        .file-preview-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(100px, 1fr));
            gap: 15px;
            margin-top: 10px;
        }

        .file-preview-item {
            position: relative;
            background: white;
            border-radius: 8px;
            padding: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            transition: var(--transition);
        }

        .file-preview-item:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(0,0,0,0.15);
        }

        .file-preview-image {
            width: 100%;
            height: 80px;
            object-fit: cover;
            border-radius: 6px;
            border: 2px solid var(--gray-light);
        }

        .file-preview-name {
            font-size: 11px;
            text-align: center;
            margin-top: 8px;
            color: var(--text-muted);
            word-break: break-all;
            line-height: 1.2;
        }

        .file-preview-remove {
            position: absolute;
            top: -6px;
            right: -6px;
            background: var(--danger);
            color: white;
            border: none;
            border-radius: 50%;
            width: 24px;
            height: 24px;
            font-size: 12px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: var(--transition);
            box-shadow: 0 2px 8px rgba(0,0,0,0.2);
        }

        .file-preview-remove:hover {
            background: #c82333;
            transform: scale(1.1);
        }

        .file-validation-message {
            margin-top: 10px;
            padding: 10px;
            border-radius: 6px;
            font-size: 13px;
            display: none;
        }

        .file-validation-message.error {
            background-color: rgba(220, 53, 69, 0.1);
            color: var(--danger);
            border: 1px solid rgba(220, 53, 69, 0.2);
            display: block;
        }

        .file-validation-message.success {
            background-color: rgba(40, 167, 69, 0.1);
            color: var(--success);
            border: 1px solid rgba(40, 167, 69, 0.2);
            display: block;
        }

        /* Pagination */
        .pagination {
            display: flex;
            justify-content: center;
            gap: 5px;
            margin-top: 40px;
        }

        .pagination-item {
            padding: 10px 16px;
            border-radius: 8px;
            text-decoration: none;
            color: var(--text-dark);
            transition: var(--transition);
            border: 2px solid transparent;
        }

        .pagination-item:hover {
            background: var(--primary);
            color: white;
            transform: translateY(-2px);
        }

        .pagination-item.active {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
        }

        /* Notification */
        .notification {
            position: fixed;
            top: 20px;
            right: 20px;
            background: white;
            padding: 15px 20px;
            border-radius: 8px;
            box-shadow: var(--shadow);
            z-index: 1001;
            display: flex;
            align-items: center;
            gap: 10px;
            animation: slideInRight 0.3s ease;
        }

        @keyframes slideInRight {
            from {
                opacity: 0;
                transform: translateX(100px);
            }
            to {
                opacity: 1;
                transform: translateX(0);
            }
        }

        .btn-close {
            background: none;
            border: none;
            font-size: 18px;
            cursor: pointer;
            color: var(--text-muted);
        }

        /* Responsive Design */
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
                flex-direction: column;
            }
            
            .logo-text i {
                margin-right: 0;
                margin-bottom: 5px;
                font-size: 1.2rem;
            }
            
            .brand-tagline, .welcome-text, .username-text, .menu-label, .menu-item span {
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
            
            .main-content {
                margin-left: 70px;
            }

            .main-content.expanded {
                margin-left: 0;
            }

            .sidebar-toggle {
                left: 80px;
                top: 10px;
            }

            .sidebar-toggle.moved {
                left: 15px;
            }

            .content {
                padding: 50px 20px 20px 20px;
            }

            .forum-actions {
                flex-direction: column;
                align-items: stretch;
                gap: 15px;
            }

            .search-box {
                max-width: none;
            }

            .forum-tabs {
                flex-wrap: wrap;
            }

            .post-header {
                flex-direction: column;
                gap: 15px;
            }

            .post-actions {
                align-self: flex-start;
            }

            .post-footer {
                flex-direction: column;
                gap: 15px;
                align-items: flex-start;
            }

            .modal {
                width: 95%;
                margin: 20px;
            }

            .file-preview-grid {
                grid-template-columns: repeat(auto-fill, minmax(80px, 1fr));
                gap: 10px;
            }
        }

        /* Enhanced hover effects */
        .forum-post:hover .poster-avatar img {
            transform: scale(1.1);
        }

        .forum-post:hover .post-action-btn {
            border-color: var(--primary);
            color: var(--primary);
        }

        /* Loading animation for images */
        .post-image img {
            opacity: 0;
            animation: fadeInImage 0.5s ease forwards;
        }

        @keyframes fadeInImage {
            to {
                opacity: 1;
            }
        }
    </style>

    <script type="text/javascript">
        function toggleSidebar() {
            const sidebar = document.querySelector('.sidebar');
            const content = document.querySelector('.main-content');
            const toggleButton = document.getElementById('sidebarToggle');

            if (sidebar) sidebar.classList.toggle('collapsed');
            if (content) content.classList.toggle('expanded');
            if (toggleButton) toggleButton.classList.toggle('moved');
        }
    </script>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePartialRendering="true"></asp:ScriptManager>
        
        <div class="dashboard-container">
            <!-- Sidebar Toggle Button -->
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
                    <div class="profile-image" runat="server" id="profileImageContainer">
                        <asp:Image ID="imgProfilePic" runat="server" ImageUrl="" />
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
                    <a href="Student - QuizBadge.aspx" class="menu-item">
                        <i class="fas fa-trophy"></i>
                        <span>Quiz Badges</span>
                    </a>
                    <a href="Student - Forum.aspx" class="menu-item active">
                        <i class="fas fa-comments"></i>
                        <span>Forum</span>
                    </a>
                    
                    <div class="menu-label">Account</div>
                    <a href="Student - Profile.aspx" class="menu-item">
                        <i class="fas fa-user"></i>
                        <span>Profile</span>
                    </a>
                    
                </div>
                
                <asp:LinkButton ID="btnLogout" runat="server" CssClass="btn-logout" OnClick="btnLogout_Click">
                <i class="fas fa-sign-out-alt"></i> Logout
            </asp:LinkButton>
            </div>
            
            <!-- Content Area -->
            <div class="main-content">
                <div class="content">
                    <div class="content-header">
                        <h1>Forum</h1>
                        <p>Discuss, share knowledge, and get help from the StudyBro community</p>
                    </div>
                    
                    <!-- Alert Message -->
                    <asp:Label ID="lblAlert" runat="server" CssClass="alert-message" Visible="false"></asp:Label>
                    
                    <!-- Forum Actions -->
                    <div class="forum-actions">
                        <div class="search-box">
                            <i class="fas fa-search"></i>
                            <asp:TextBox ID="txtSearch" runat="server" placeholder="Search forum posts..."></asp:TextBox>
                            <asp:Button ID="btnSearch" runat="server" Text="Search" style="display:none;" OnClick="btnSearch_Click" />
                        </div>
                        
                        <button type="button" class="btn-primary" id="btnNewPost">
                            <i class="fas fa-plus"></i> New Post
                        </button>
                    </div>
                    
                    <!-- Forum Category Tabs -->
                    <div class="forum-tabs">
                        <div class="forum-tab active" data-category="all">All Posts</div>
                        <div class="forum-tab" data-category="programming">Programming</div>
                        <div class="forum-tab" data-category="database">Database</div>
                        <div class="forum-tab" data-category="webdev">Web Development</div>
                        <div class="forum-tab" data-category="questions">Questions</div>
                    </div>
                    
                    <!-- Forum Posts List -->
                    <div class="forum-posts">
                        <asp:Repeater ID="rptPosts" runat="server" OnItemCommand="rptPosts_ItemCommand" OnItemDataBound="rptPosts_ItemDataBound">
                            <ItemTemplate>
                                <div class="forum-post" data-post-id='<%# Eval("PostID") %>'>
                                    <div class="post-header">
                                        <div class="post-info">
                                            <div class="poster-avatar" runat="server" id="posterAvatarContainer">
                                                <asp:Image ID="imgPosterAvatar" runat="server" 
                                                    ImageUrl="" 
                                                    AlternateText="User Avatar" 
                                                    Width="50px" Height="50px" 
                                                    style="border-radius: 50%; object-fit: cover;" />
                                            </div>
                                            <div class="post-meta">
                                                <h3><%# Eval("Title") %></h3>
                                                <div class="post-meta-details">
                                                    <span><i class="fas fa-user"></i> <%# Eval("Username") %></span>
                                                    <span><i class="fas fa-tag"></i> <%# Eval("Category") %></span>
                                                    <span><i class="far fa-clock"></i> <%# Eval("PostDate", "{0:MMM dd, yyyy}") %></span>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="post-actions">
                                            <asp:LinkButton ID="lnkDelete" runat="server" CommandName="Delete" CommandArgument='<%# Eval("PostID") %>' 
                                                CssClass="post-action-btn" ToolTip="Delete Post"
                                                OnClientClick="return confirmDelete(this);" Visible="false">
                                                <i class="fas fa-trash-alt"></i>
                                            </asp:LinkButton>
                                        </div>
                                    </div>
                                    <div class="post-content">
                                        <%# Eval("Content") %>
                                        <div class="post-image" id='postImages' runat="server" visible='<%# Convert.ToInt32(Eval("ImageCount")) > 0 %>'>
                                            <!-- Images will be loaded via code-behind -->
                                        </div>
                                    </div>
                                    <div class="post-footer">
                                        <div class="post-stats">
                                            <div class="post-stat">
                                                <i class="far fa-thumbs-up"></i>
                                                <span><%# Eval("Likes") %> Likes</span>
                                            </div>
                                            <div class="post-stat">
                                                <i class="far fa-comment"></i>
                                                <span><%# Eval("Comments") %> Comments</span>
                                            </div>
                                        </div>
                                        <asp:LinkButton ID="lnkViewDetails" runat="server" CommandName="ViewDetails" CommandArgument='<%# Eval("PostID") %>'
                                            CssClass="btn-card" Text="View Discussion">
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                    
                    <!-- Pagination -->
                    <div class="pagination">
                        <asp:Repeater ID="rptPagination" runat="server" OnItemCommand="rptPagination_ItemCommand">
                            <ItemTemplate>
                                <asp:LinkButton ID="lnkPage" runat="server" 
                                    CssClass='<%# (Container.DataItem != null && ViewState["CurrentPage"] != null && Container.DataItem.ToString() == ViewState["CurrentPage"].ToString()) ? "pagination-item active" : "pagination-item" %>'
                                    CommandName="Page" CommandArgument='<%# Container.DataItem %>'>
                                    <%# Container.DataItem %>
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                    
                </div>
            </div>
        </div>
        
        <!-- Create Post Modal -->
        <div class="modal-backdrop" id="postModal" style="display: none;">
            <div class="modal">
                <div class="modal-header">
                    <h2 id="modalTitle">Create New Post</h2>
                    <button type="button" class="modal-close" id="closeModal">&times;</button>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <label for="ddlCategory">Category:</label>
                        <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-control">
                            <asp:ListItem Value="programming">Programming</asp:ListItem>
                            <asp:ListItem Value="database">Database</asp:ListItem>
                            <asp:ListItem Value="webdev">Web Development</asp:ListItem>
                            <asp:ListItem Value="questions">Questions</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <label for="txtPostTitle">Title:</label>
                        <asp:TextBox ID="txtPostTitle" runat="server" CssClass="form-control" placeholder="Enter post title"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="txtPostTitle"
                            ErrorMessage="Title is required" Display="Dynamic" ForeColor="Red" ValidationGroup="PostValidation">
                        </asp:RequiredFieldValidator>
                    </div>
                    <div class="form-group">
                        <label for="txtPostContent">Content:</label>
                        <asp:TextBox ID="txtPostContent" runat="server" CssClass="form-control" TextMode="MultiLine"
                            placeholder="Write your post content here"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvContent" runat="server" ControlToValidate="txtPostContent"
                            ErrorMessage="Content is required" Display="Dynamic" ForeColor="Red" ValidationGroup="PostValidation">
                        </asp:RequiredFieldValidator>
                    </div>
                    <div class="form-group">
                        <label for="fuPostImage">Upload Images (Optional):</label>
                        <asp:FileUpload ID="fuPostImage" runat="server" CssClass="form-control" 
                            accept="image/*" AllowMultiple="true" />
                        <small class="form-text text-muted">Supported formats: JPG, PNG, GIF, BMP. Max size: 2MB per image</small>
                        
                        <!-- File Preview Container -->
                        <div class="file-preview-container" id="filePreviewContainer">
                            <div style="font-size: 14px; color: var(--text-dark); margin-bottom: 10px;">
                                <i class="fas fa-images"></i> Selected Images:
                            </div>
                            <div class="file-preview-grid" id="filePreviewGrid">
                                <!-- Preview items will be added here -->
                            </div>
                        </div>
                        
                        <!-- Validation Message -->
                        <div class="file-validation-message" id="fileValidationMessage">
                            <!-- Validation messages will appear here -->
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" id="cancelPost">Cancel</button>
                    <asp:Button ID="btnSavePost" runat="server" Text="Save Post" CssClass="btn-primary" 
                        OnClick="btnSavePost_Click" ValidationGroup="PostValidation" />
                </div>
            </div>
        </div>
        
        <!-- Delete Confirmation Modal -->
        <div class="modal-backdrop" id="deleteModal" style="display: none;">
            <div class="modal">
                <div class="modal-header">
                    <h2>Confirm Delete</h2>
                    <button type="button" class="modal-close" id="closeDeleteModal" onclick="closeDeleteModalFunction()">&times;</button>
                </div>
                <div class="modal-body">
                    <asp:HiddenField ID="hdnDeletePostID" runat="server" Value="0" />
                    <div style="text-align: center; padding: 20px;">
                        <i class="fas fa-exclamation-triangle" style="font-size: 48px; color: #dc3545; margin-bottom: 15px;"></i>
                        <p>Are you sure you want to delete this post? This action cannot be undone.</p>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" id="cancelDelete" onclick="closeDeleteModalFunction()">Cancel</button>
                    <asp:Button ID="btnConfirmDelete" runat="server" Text="Delete" CssClass="btn-danger" 
                        OnClick="btnConfirmDelete_Click" />
                </div>
            </div>
        </div>
        
        <!-- Image View Modal -->
        <div class="modal-backdrop" id="imageModal" style="display: none;">
            <div class="modal" style="max-width: 80%; max-height: 80%;">
                <div class="modal-header">
                    <h2>Image Preview</h2>
                    <button type="button" class="modal-close" onclick="closeImageModal()">&times;</button>
                </div>
                <div class="modal-body" style="text-align: center;">
                    <img id="modalImage" src="" alt="Image Preview" style="max-width: 100%; max-height: 60vh; object-fit: contain;" />
                </div>
            </div>
        </div>
        
    </form>

    <!-- JavaScript for Modal Functionality -->
    <script type="text/javascript">
        // Global variables for file management
        let selectedFiles = [];
        let validatedFiles = [];

        console.log("Script loaded"); // Debug log

        document.addEventListener("DOMContentLoaded", function () {
            console.log("DOM loaded, initializing..."); // Debug log
            initializeFileUpload();
            initializeModalControls();
            initializeTabFilters();
            initializeSearch();
            initializeKeyboardEvents();
        });

        // Initialize keyboard events
        function initializeKeyboardEvents() {
            document.addEventListener('keydown', function(e) {
                if (e.key === 'Escape') {
                    // Close any open modals when ESC is pressed
                    const postModal = document.getElementById('postModal');
                    const deleteModal = document.getElementById('deleteModal');
                    const imageModal = document.getElementById('imageModal');
                    
                    if (postModal && postModal.style.display === 'flex') {
                        closePostModal();
                    }
                    if (deleteModal && deleteModal.style.display === 'flex') {
                        closeDeleteModalFunction();
                    }
                    if (imageModal && imageModal.style.display === 'flex') {
                        closeImageModal();
                    }
                }
            });
        }

        // File Upload Initialization
        function initializeFileUpload() {
            const fileUpload = document.getElementById("<%=fuPostImage.ClientID%>");
            if (fileUpload) {
                fileUpload.addEventListener("change", function (event) {
                    handleFileSelection(event.target);
                });
            }
        }

        // Handle file selection and validation
        function handleFileSelection(fileInput) {
            const files = Array.from(fileInput.files);
            selectedFiles = [];
            validatedFiles = [];

            if (files.length === 0) {
                hideFilePreview();
                return;
            }

            const validationResult = validateFiles(files);

            if (validationResult.validFiles.length > 0) {
                validatedFiles = validationResult.validFiles;
                showFilePreview(validationResult.validFiles);
                showValidationMessage(
                    `${validationResult.validFiles.length} file(s) selected successfully.`,
                    'success'
                );
            }

            if (validationResult.errors.length > 0) {
                showValidationMessage(
                    validationResult.errors.join('\n'),
                    'error'
                );
            }
        }

        // Validate selected files
        function validateFiles(files) {
            const allowedTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif', 'image/bmp'];
            const allowedExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp'];
            const maxSize = 2 * 1024 * 1024; // 2MB

            const validFiles = [];
            const errors = [];

            files.forEach(file => {
                const fileName = file.name.toLowerCase();
                const fileType = file.type.toLowerCase();
                const fileSize = file.size;

                // Check extension
                const hasValidExtension = allowedExtensions.some(ext => fileName.endsWith(ext));

                // Check MIME type
                const hasValidMimeType = allowedTypes.includes(fileType);

                if (!hasValidExtension || !hasValidMimeType) {
                    errors.push(`${file.name}: Invalid file type. Only JPG, PNG, GIF, and BMP files are allowed.`);
                    return;
                }

                if (fileSize > maxSize) {
                    errors.push(`${file.name}: File too large. Maximum size is 2MB.`);
                    return;
                }

                validFiles.push(file);
            });

            return { validFiles, errors };
        }

        // Show file preview
        function showFilePreview(files) {
            const container = document.getElementById('filePreviewContainer');
            const grid = document.getElementById('filePreviewGrid');

            if (!container || !grid) return;

            // Clear existing previews
            grid.innerHTML = '';

            // Show container
            container.classList.add('has-files');

            files.forEach((file, index) => {
                const reader = new FileReader();
                reader.onload = function (e) {
                    const previewItem = createPreviewItem(file, e.target.result, index);
                    grid.appendChild(previewItem);
                };
                reader.readAsDataURL(file);
            });
        }

        // Create preview item element
        function createPreviewItem(file, src, index) {
            const item = document.createElement('div');
            item.className = 'file-preview-item';
            item.setAttribute('data-index', index);

            item.innerHTML = `
                <img src="${src}" alt="${file.name}" class="file-preview-image">
                <div class="file-preview-name">${file.name}</div>
                <button type="button" class="file-preview-remove" onclick="removePreviewItem(${index})">
                    <i class="fas fa-times"></i>
                </button>
            `;

            return item;
        }

        // Remove preview item
        function removePreviewItem(index) {
            // Remove from arrays
            validatedFiles.splice(index, 1);

            // Update file input
            updateFileInput();

            // Refresh preview
            if (validatedFiles.length > 0) {
                showFilePreview(validatedFiles);
            } else {
                hideFilePreview();
            }

            showValidationMessage(
                `File removed. ${validatedFiles.length} file(s) remaining.`,
                'success'
            );
        }

        // Update file input with remaining files
        function updateFileInput() {
            const fileInput = document.getElementById("<%=fuPostImage.ClientID%>");
            if (!fileInput) return;

            const dt = new DataTransfer();
            validatedFiles.forEach(file => {
                dt.items.add(file);
            });
            fileInput.files = dt.files;
        }

        // Hide file preview
        function hideFilePreview() {
            const container = document.getElementById('filePreviewContainer');
            const grid = document.getElementById('filePreviewGrid');

            if (container) {
                container.classList.remove('has-files');
            }

            if (grid) {
                grid.innerHTML = '';
            }

            hideValidationMessage();
        }

        // Show validation message
        function showValidationMessage(message, type) {
            const messageEl = document.getElementById('fileValidationMessage');
            if (!messageEl) return;

            messageEl.className = `file-validation-message ${type}`;
            messageEl.textContent = message;
        }

        // Hide validation message
        function hideValidationMessage() {
            const messageEl = document.getElementById('fileValidationMessage');
            if (messageEl) {
                messageEl.className = 'file-validation-message';
                messageEl.textContent = '';
            }
        }

        // Modal Controls Initialization
        function initializeModalControls() {
            // New Post Button
            const btnNewPost = document.getElementById("btnNewPost");
            if (btnNewPost) {
                console.log("New Post button found, adding event listener"); // Debug log
                btnNewPost.addEventListener("click", function (e) {
                    e.preventDefault();
                    console.log("New Post button clicked"); // Debug log
                    openNewPostModal();
                });
            } else {
                console.error("New Post button not found!"); // Debug log
            }

            // Close Modal Buttons
            const closeModal = document.getElementById("closeModal");
            if (closeModal) {
                closeModal.addEventListener("click", function (e) {
                    e.preventDefault();
                    closePostModal();
                });
            }

            const cancelPost = document.getElementById("cancelPost");
            if (cancelPost) {
                cancelPost.addEventListener("click", function (e) {
                    e.preventDefault();
                    closePostModal();
                });
            }

            const closeDeleteModal = document.getElementById("closeDeleteModal");
            if (closeDeleteModal) {
                closeDeleteModal.addEventListener("click", function (e) {
                    e.preventDefault();
                    e.stopPropagation();
                    closeDeleteModalFunction();
                });
            }

            const cancelDelete = document.getElementById("cancelDelete");
            if (cancelDelete) {
                cancelDelete.addEventListener("click", function (e) {
                    e.preventDefault();
                    e.stopPropagation();
                    closeDeleteModalFunction();
                });
            }

            // Modal backdrop click to close
            const postModal = document.getElementById('postModal');
            if (postModal) {
                postModal.addEventListener('click', function (e) {
                    if (e.target === this) {
                        closePostModal();
                    }
                });
            }

            const deleteModal = document.getElementById('deleteModal');
            if (deleteModal) {
                deleteModal.addEventListener('click', function (e) {
                    if (e.target === this) {
                        closeDeleteModalFunction();
                    }
                });
            }

            const imageModal = document.getElementById('imageModal');
            if (imageModal) {
                imageModal.addEventListener('click', function (e) {
                    if (e.target === this) {
                        closeImageModal();
                    }
                });
            }
        }

        // Open new post modal
        function openNewPostModal() {
            console.log("Opening new post modal"); // Debug log
            
            const modal = document.getElementById("postModal");
            if (!modal) {
                console.error("Post modal not found!");
                return;
            }

            // Reset form
            const modalTitle = document.getElementById("modalTitle");
            if (modalTitle) modalTitle.innerText = "Create New Post";
            
            const titleInput = document.getElementById("<%=txtPostTitle.ClientID%>");
            if (titleInput) titleInput.value = "";
            
            const contentInput = document.getElementById("<%=txtPostContent.ClientID%>");
            if (contentInput) contentInput.value = "";
            
            const categorySelect = document.getElementById("<%=ddlCategory.ClientID%>");
            if (categorySelect) categorySelect.selectedIndex = 0;

            // Clear file upload
            const fileUpload = document.getElementById("<%=fuPostImage.ClientID%>");
            if (fileUpload) {
                fileUpload.value = "";
            }

            // Reset file arrays and preview
            selectedFiles = [];
            validatedFiles = [];
            hideFilePreview();

            // Show modal
            modal.style.display = "flex";
            console.log("Modal should now be visible"); // Debug log
        }

        // Close post modal
        function closePostModal() {
            console.log("Closing post modal"); // Debug log
            const modal = document.getElementById("postModal");
            if (modal) {
                modal.style.display = "none";
            }
            hideFilePreview();
            selectedFiles = [];
            validatedFiles = [];
        }

        // Close delete modal function with proper naming to avoid conflicts
        function closeDeleteModalFunction() {
            const modal = document.getElementById("deleteModal");
            if (modal) {
                modal.style.display = "none";
                console.log("Delete modal closed"); // Debug log
            }
        }

        // Global function to close delete modal (can be called from anywhere)
        window.closeDeleteModal = function() {
            closeDeleteModalFunction();
        }

        // Tab Filters Initialization
        function initializeTabFilters() {
            const tabs = document.querySelectorAll(".forum-tab");
            tabs.forEach(tab => {
                tab.addEventListener("click", function () {
                    // Remove active class from all tabs
                    tabs.forEach(t => t.classList.remove("active"));
                    // Add active class to clicked tab
                    this.classList.add("active");

                    // Filter posts based on category
                    const category = this.getAttribute("data-category");
                    filterPostsByCategory(category);
                });
            });
        }

        // Filter posts by category
        function filterPostsByCategory(category) {
            const posts = document.querySelectorAll(".forum-post");

            posts.forEach(post => {
                if (category === "all") {
                    post.style.display = "block";
                } else {
                    const postCategory = post.querySelector(".post-meta-details span:nth-child(2)");
                    if (postCategory) {
                        const categoryText = postCategory.textContent.trim().toLowerCase();
                        if (categoryText.includes(category)) {
                            post.style.display = "block";
                        } else {
                            post.style.display = "none";
                        }
                    }
                }
            });
        }

        // Search Initialization
        function initializeSearch() {
            const searchInput = document.getElementById("<%=txtSearch.ClientID%>");
            if (searchInput) {
                searchInput.addEventListener("keyup", function (event) {
                    if (event.key === "Enter") {
                        const searchButton = document.getElementById("<%=btnSearch.ClientID%>");
                        if (searchButton) searchButton.click();
                    }
                });
            }
        }

        // Image modal functions
        window.openImageModal = function (imageSrc) {
            const modal = document.getElementById('imageModal');
            const modalImg = document.getElementById('modalImage');
            if (modal && modalImg) {
                modal.style.display = 'flex';
                modalImg.src = imageSrc;
            }
        }

        window.closeImageModal = function () {
            const modal = document.getElementById('imageModal');
            if (modal) {
                modal.style.display = 'none';
            }
        }

        // Global functions for server-side calls
        function openDeleteModal(postId) {
            console.log("Opening delete modal for post ID:", postId); // Debug log
            document.getElementById("<%=hdnDeletePostID.ClientID%>").value = postId;
            const modal = document.getElementById("deleteModal");
            if (modal) {
                modal.style.display = "flex";
                console.log("Delete modal opened"); // Debug log
            }
        }

        function confirmDelete(linkButton) {
            console.log("Confirm delete called"); // Debug log
            const postId = linkButton.getAttribute('data-postid') ||
                linkButton.closest('.forum-post').getAttribute('data-post-id');
            if (postId) {
                console.log("Post ID found:", postId); // Debug log
                document.getElementById("<%=hdnDeletePostID.ClientID%>").value = postId;
                const modal = document.getElementById("deleteModal");
                if (modal) {
                    modal.style.display = "flex";
                    console.log("Delete modal should now be visible"); // Debug log
                }
            } else {
                console.error("No post ID found"); // Debug log
            }
            return false; // Prevent immediate postback
        }

        function showNotification(message, type) {
            // Enhanced notification system
            const notification = document.createElement('div');
            notification.className = 'notification';
            notification.innerHTML = `
                <i class="fas fa-${type === 'success' ? 'check-circle' : 'exclamation-circle'}"></i>
                <span>${message}</span>
                <button class="btn-close" onclick="this.parentElement.remove()">&times;</button>
            `;

            document.body.appendChild(notification);

            // Auto remove after 5 seconds
            setTimeout(() => {
                if (notification.parentElement) {
                    notification.remove();
                }
            }, 5000);
        }
    </script>
</body>
</html>