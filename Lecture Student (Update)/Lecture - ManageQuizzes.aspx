<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Lecture - ManageQuizzes.aspx.cs" Inherits="Lecture_Student__Update_.Lecture___ManageQuizzes" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Manage Quizzes - StudyBro</title>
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

        .content-container {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        .toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 1px solid #e9ecef;
        }

        .search-section {
            display: flex;
            gap: 15px;
            align-items: center;
        }

        .action-buttons-toolbar {
            display: flex;
            gap: 10px;
            align-items: center;
        }

        .form-control {
            padding: 10px 15px;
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

        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 8px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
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
        }

        .btn-warning {
            background: linear-gradient(135deg, #ffc107, #e0a800);
            color: #212529;
        }

        .btn-warning:hover {
            background: linear-gradient(135deg, #e0a800, #ffc107);
        }

        .btn-danger {
            background: linear-gradient(135deg, #dc3545, #c82333);
            color: white;
        }

        .btn-danger:hover {
            background: linear-gradient(135deg, #c82333, #dc3545);
        }

        .btn-sm {
            padding: 6px 12px;
            font-size: 0.875rem;
            margin-right: 5px;
        }

        .quiz-grid {
            display: grid;
            gap: 20px;
        }

        .quiz-card {
            border: 1px solid #e9ecef;
            border-radius: 10px;
            padding: 20px;
            background: #fff;
            box-shadow: 0 2px 5px rgba(0,0,0,0.05);
            transition: transform 0.2s, box-shadow 0.2s;
        }

        .quiz-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }

        .quiz-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 15px;
        }

        .quiz-title {
            font-size: 1.25rem;
            font-weight: 600;
            color: #333;
            margin-bottom: 5px;
        }

        .quiz-course {
            color: #40E0D0;
            font-weight: 500;
            font-size: 0.9rem;
        }

        .quiz-actions {
            display: flex;
            gap: 5px;
        }

        .quiz-info {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 15px;
            margin-bottom: 15px;
        }

        .info-item {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 0.9rem;
            color: #666;
        }

        .info-item i {
            color: #40E0D0;
            width: 16px;
        }

        .quiz-description {
            color: #666;
            font-size: 0.95rem;
            line-height: 1.5;
            margin-bottom: 15px;
            border-left: 3px solid #40E0D0;
            padding-left: 15px;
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

        .alert-info {
            background: #d1ecf1;
            color: #0c5460;
            border: 1px solid #bee5eb;
        }

        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #6c757d;
        }

        .empty-state i {
            font-size: 4rem;
            margin-bottom: 20px;
            opacity: 0.5;
        }

        .empty-state h3 {
            margin-bottom: 10px;
            font-size: 1.5rem;
        }

        .stats-bar {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }

        .stat-item {
            text-align: center;
        }

        .stat-number {
            font-size: 1.5rem;
            font-weight: 600;
            color: #40E0D0;
        }

        .stat-label {
            font-size: 0.85rem;
            color: #666;
            margin-top: 3px;
        }

        @media (max-width: 768px) {
            .toolbar {
                flex-direction: column;
                align-items: stretch;
                gap: 15px;
            }

            .search-section {
                flex-direction: column;
            }

            .action-buttons-toolbar {
                justify-content: center;
                flex-wrap: wrap;
            }

            .quiz-header {
                flex-direction: column;
                gap: 15px;
            }

            .quiz-actions {
                justify-content: flex-start;
            }
        }
    </style>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <!-- Header -->
            <div class="header">
                <h1><i class="fas fa-tasks"></i> Manage Quizzes</h1>
                <p>View, edit, and manage all your quizzes</p>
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

            <asp:Panel ID="pnlInfo" runat="server" CssClass="alert alert-info" Visible="false">
                <i class="fas fa-info-circle"></i>
                <asp:Label ID="lblInfo" runat="server"></asp:Label>
            </asp:Panel>

            <!-- Content -->
            <div class="content-container">
                <!-- Stats Bar -->
                <div class="stats-bar">
                    <div class="stat-item">
                        <div class="stat-number">
                            <asp:Label ID="lblTotalQuizzes" runat="server" Text="0"></asp:Label>
                        </div>
                        <div class="stat-label">Total Quizzes</div>
                    </div>
                    <div class="stat-item">
                        <div class="stat-number">
                            <asp:Label ID="lblTotalQuestions" runat="server" Text="0"></asp:Label>
                        </div>
                        <div class="stat-label">Total Questions</div>
                    </div>
                    <div class="stat-item">
                        <div class="stat-number">
                            <asp:Label ID="lblAvgPassingScore" runat="server" Text="0"></asp:Label>%
                        </div>
                        <div class="stat-label">Avg Passing Score</div>
                    </div>
                </div>

                <!-- Toolbar -->
                <div class="toolbar">
                    <div class="search-section">
                        <asp:DropDownList ID="ddlCourseFilter" runat="server" CssClass="form-control" 
                                        AutoPostBack="true" OnSelectedIndexChanged="ddlCourseFilter_SelectedIndexChanged">
                        </asp:DropDownList>
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" 
                                   placeholder="Search quizzes..."></asp:TextBox>
                        <asp:Button ID="btnSearch" runat="server" CssClass="btn btn-primary" 
                                  Text="Search" OnClick="btnSearch_Click" />
                    </div>
                    <div class="action-buttons-toolbar">
                        <asp:Button ID="btnBackToCreate" runat="server" CssClass="btn btn-success" 
                                  Text="Back to Create Quiz" OnClick="btnBackToCreate_Click" />
                    </div>
                </div>

                <!-- Quiz List -->
                <div class="quiz-grid">
                    <asp:Repeater ID="rptQuizzes" runat="server" OnItemCommand="rptQuizzes_ItemCommand">
                        <ItemTemplate>
                            <div class="quiz-card">
                                <div class="quiz-header">
                                    <div>
                                        <div class="quiz-title"><%# Eval("Title") %></div>
                                        <div class="quiz-course"><%# Eval("CourseTitle") %></div>
                                    </div>
                                    <div class="quiz-actions">
                                        <asp:Button ID="btnEdit" runat="server" CssClass="btn btn-warning btn-sm" 
                                                  Text="Edit" CommandName="Edit" 
                                                  CommandArgument='<%# Eval("QuizID") %>' />
                                        <asp:Button ID="btnDelete" runat="server" CssClass="btn btn-danger btn-sm" 
                                                  Text="Delete" CommandName="Delete" 
                                                  CommandArgument='<%# Eval("QuizID") %>' 
                                                  OnClientClick="return confirmDelete();" />
                                    </div>
                                </div>

                                <div class="quiz-description">
                                    <%# !string.IsNullOrEmpty(Eval("Description").ToString()) ? Eval("Description") : "<em>No description provided</em>" %>
                                </div>

                                <div class="quiz-info">
                                    <div class="info-item">
                                        <i class="fas fa-question-circle"></i>
                                        <span><%# Eval("QuestionCount") %> Questions</span>
                                    </div>
                                    <div class="info-item">
                                        <i class="fas fa-percentage"></i>
                                        <span><%# Eval("PassingScore") %>% Passing Score</span>
                                    </div>
                                    <div class="info-item">
                                        <i class="fas fa-id-card"></i>
                                        <span>Quiz ID: <%# Eval("QuizID") %></span>
                                    </div>
                                    <div class="info-item">
                                        <i class="fas fa-users"></i>
                                        <span><%# Eval("AttemptCount", "{0:N0}") %> Attempts</span>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <!-- Empty State -->
                <asp:Panel ID="pnlEmptyState" runat="server" CssClass="empty-state" Visible="false">
                    <i class="fas fa-clipboard-list"></i>
                    <h3>No quizzes found</h3>
                    <p>You haven't created any quizzes yet, or no quizzes match your search criteria.</p>
                    <a href="Lecture - CreateQuiz.aspx" class="btn btn-primary" style="margin-top: 20px;">
                        <i class="fas fa-plus"></i> Create Your First Quiz
                    </a>
                </asp:Panel>
            </div>
        </div>

        <!-- Hidden Fields -->
        <asp:HiddenField ID="hfRefreshStats" runat="server" />
    </form>

    <script>
        function confirmDelete() {
            return confirm('Are you sure you want to delete this quiz? This action cannot be undone and will also delete all associated questions and student attempts.');
        }

        // Auto-refresh stats when page loads
        window.onload = function() {
            var hfRefresh = document.getElementById('<%= hfRefreshStats.ClientID %>');
            if (hfRefresh && hfRefresh.value === '') {
                hfRefresh.value = 'loaded';
                __doPostBack('<%= hfRefreshStats.UniqueID %>', '');
            }
        };
    </script>

</body>
</html>
