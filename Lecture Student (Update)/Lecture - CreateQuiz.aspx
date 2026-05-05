<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Lecture - CreateQuiz.aspx.cs" Inherits="Lecture_Student__Update_.Lecture___CreateQuiz" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
 <title>Create Quiz - StudyBro</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background-color: #f8f9fa;
            color: #333;
            line-height: 1.6;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }

        .breadcrumb {
            background: rgba(255, 255, 255, 0.9);
            padding: 15px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 0.9rem;
            border: 1px solid #e9ecef;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .breadcrumb-left {
            display: flex;
            align-items: center;
        }

        .breadcrumb a {
            color: #40E0D0;
            text-decoration: none;
            margin: 0 5px;
        }

        .breadcrumb a:hover {
            text-decoration: underline;
        }

        .btn-dashboard {
            background: linear-gradient(135deg, #6c757d, #545b62);
            color: white;
            padding: 8px 16px;
            border: none;
            border-radius: 6px;
            font-size: 0.875rem;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.3s ease;
        }

        .btn-dashboard:hover {
            background: linear-gradient(135deg, #545b62, #6c757d);
            transform: translateY(-1px);
            color: white;
            text-decoration: none;
        }

        .header {
            background: linear-gradient(135deg, #40E0D0, #20b2aa);
            color: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 30px;
            text-align: center;
        }

        .header h1 {
            font-size: 2.5rem;
            margin-bottom: 10px;
        }

        .form-container {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }

        .form-section {
            margin-bottom: 30px;
        }

        .section-title {
            font-size: 1.3rem;
            color: #333;
            margin-bottom: 15px;
            padding-bottom: 8px;
            border-bottom: 2px solid #40E0D0;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-label {
            display: block;
            font-weight: 600;
            margin-bottom: 8px;
            color: #333;
        }

        .form-control {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e9ecef;
            border-radius: 8px;
            font-size: 1rem;
            transition: border-color 0.3s;
        }

        .form-control:focus {
            outline: none;
            border-color: #40E0D0;
            box-shadow: 0 0 0 3px rgba(64, 224, 208, 0.1);
        }

        .questions-container {
            border: 2px dashed #e9ecef;
            border-radius: 10px;
            padding: 20px;
            min-height: 200px;
        }

        .question-item {
            background: #f8f9fa;
            border: 1px solid #e9ecef;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 20px;
            position: relative;
        }

        .question-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
        }

        .question-number {
            background: #40E0D0;
            color: white;
            padding: 5px 12px;
            border-radius: 15px;
            font-weight: 600;
            font-size: 0.9rem;
        }

        .btn-remove {
            background: #dc3545;
            color: white;
            border: none;
            padding: 8px 12px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 0.8rem;
        }

        .btn-remove:hover {
            background: #c82333;
        }

        .options-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
            margin-top: 15px;
        }

        .option-group {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .option-label {
            background: #40E0D0;
            color: white;
            padding: 8px 12px;
            border-radius: 50%;
            font-weight: 600;
            min-width: 35px;
            text-align: center;
        }

        .correct-answer-section {
            margin-top: 15px;
            padding: 15px;
            background: rgba(40, 167, 69, 0.1);
            border-radius: 8px;
            border-left: 4px solid #28a745;
        }

        .btn {
            padding: 12px 25px;
            border: none;
            border-radius: 8px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-right: 10px;
            text-decoration: none;
            display: inline-block;
            text-align: center;
        }

        .btn-primary {
            background: linear-gradient(135deg, #40E0D0, #20b2aa);
            color: white;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, #20b2aa, #40E0D0);
            transform: translateY(-2px);
        }

        .btn-success {
            background: linear-gradient(135deg, #28a745, #20a442);
            color: white;
        }

        .btn-success:hover {
            background: linear-gradient(135deg, #20a442, #28a745);
            transform: translateY(-2px);
        }

        .btn-secondary {
            background: #6c757d;
            color: white;
        }

        .btn-secondary:hover {
            background: #545b62;
        }

        .btn-warning {
            background: linear-gradient(135deg, #ffc107, #e0a800);
            color: #212529;
        }

        .btn-warning:hover {
            background: linear-gradient(135deg, #e0a800, #ffc107);
        }

        .action-buttons {
            text-align: center;
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #e9ecef;
        }

        .alert {
            padding: 15px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-weight: 500;
        }

        .alert-success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .alert-error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }

        .empty-state {
            text-align: center;
            padding: 40px;
            color: #6c757d;
        }

        .empty-state i {
            font-size: 3rem;
            margin-bottom: 15px;
            opacity: 0.5;
        }

        @media (max-width: 768px) {
            .options-grid {
                grid-template-columns: 1fr;
            }
            
            .action-buttons .btn {
                display: block;
                margin: 10px 0;
                width: 100%;
            }

            .breadcrumb {
                flex-direction: column;
                gap: 10px;
                align-items: stretch;
                text-align: center;
            }
        }
    </style>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" /></head>
<body>
  <form id="form1" runat="server">
        <div class="container">
            <!-- Navigation Bar -->
            <div class="breadcrumb">
                <div class="breadcrumb-left">
                    <i class="fas fa-home"></i> 
                    <a href="Lecture - Dashboard.aspx">Dashboard</a> / 
                    Create Quiz
                </div>
                <a href="Lecture - Dashboard.aspx" class="btn-dashboard">
                    <i class="fas fa-tachometer-alt"></i>
                    Back to Dashboard
                </a>
            </div>

            <!-- Header -->
            <div class="header">
                <h1><i class="fas fa-quiz"></i> Create Quiz</h1>
                <p>Design interactive quizzes for your students</p>
            </div>

            <!-- Messages -->
            <asp:Panel ID="pnlSuccess" runat="server" CssClass="alert alert-success" Visible="false">
                <i class="fas fa-check-circle"></i>
                <asp:Label ID="lblSuccess" runat="server"></asp:Label>
            </asp:Panel>

            <asp:Panel ID="pnlError" runat="server" CssClass="alert alert-error" Visible="false">
                <i class="fas fa-exclamation-circle"></i>
                <asp:Label ID="lblError" runat="server"></asp:Label>
            </asp:Panel>

            <!-- Quiz Information -->
            <div class="form-container">
                <div class="form-section">
                    <h2 class="section-title"><i class="fas fa-info-circle"></i> Quiz Information</h2>
                    
                    <div class="form-group">
                        <label class="form-label">Course *</label>
                        <asp:DropDownList ID="ddlCourses" runat="server" CssClass="form-control">
                        </asp:DropDownList>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Quiz Title *</label>
                        <asp:TextBox ID="txtQuizTitle" runat="server" CssClass="form-control" 
                                   placeholder="Enter quiz title (e.g., Chapter 1 Quiz)"></asp:TextBox>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Description</label>
                        <asp:TextBox ID="txtQuizDescription" runat="server" CssClass="form-control" 
                                   TextMode="MultiLine" Rows="3" 
                                   placeholder="Describe what this quiz covers"></asp:TextBox>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">Passing Score (%) *</label>
                        <asp:TextBox ID="txtPassingScore" runat="server" CssClass="form-control" 
                                   Text="70" placeholder="70" style="width: 120px;"></asp:TextBox>
                    </div>
                </div>
            </div>

            <!-- Questions -->
            <div class="form-container">
                <div class="form-section">
                    <h2 class="section-title"><i class="fas fa-question-circle"></i> Quiz Questions</h2>
                    
                    <div class="questions-container">
                        <asp:PlaceHolder ID="phQuestions" runat="server"></asp:PlaceHolder>
                        
                        <div id="emptyState" runat="server" class="empty-state">
                            <i class="fas fa-plus-circle"></i>
                            <h3>No questions added yet</h3>
                            <p>Click "Add Question" to start building your quiz</p>
                        </div>
                    </div>
                    
                    <div style="margin-top: 20px;">
                        <asp:Button ID="btnAddQuestion" runat="server" CssClass="btn btn-primary" 
                                  Text="Add Question" OnClick="btnAddQuestion_Click" />
                    </div>
                </div>
            </div>

            <!-- Action Buttons -->
            <div class="action-buttons">
                <asp:Button ID="btnSaveQuiz" runat="server" CssClass="btn btn-success" 
                          Text="Save Quiz" OnClick="btnSaveQuiz_Click" />
                <asp:Button ID="btnCancel" runat="server" CssClass="btn btn-secondary" 
                          Text="Cancel" OnClick="btnCancel_Click" />
                <a href="Lecture - ManageQuizzes.aspx" class="btn btn-warning">
                    <i class="fas fa-list"></i> Manage Existing Quizzes
                </a>
            </div>
        </div>

        <!-- Hidden field to track question count -->
        <asp:HiddenField ID="hfQuestionCount" runat="server" Value="0" />
    </form>

    <script>
        function confirmDelete(questionNum) {
            return confirm('Are you sure you want to remove Question ' + questionNum + '?');
        }
    </script></body>
</html>
