<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Student - QuizTaking.aspx.cs" Inherits="Student.QuizTaking" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>StudyBro - Quiz Taking</title>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <!-- Font Awesome -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />
    
    <style>
 :root {
    --primary: #40E0D0;
    --primary-dark: #2fc4b5;
    --secondary: #333333;
    --light: #ffffff;
    --gray: #f8f9fa;
    --text-muted: #6c757d;
    --success: #28a745;
    --danger: #dc3545;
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
    padding: 0;
}

.quiz-container {
    width: 100%;
    max-width: 100%;
    margin: 0;
    padding: 20px;
}

.quiz-card {
    background: white;
    width: 100%;
    margin-bottom: 20px;
}

.quiz-header {
    background-color: var(--primary);
    color: white;
    padding: 30px;
    text-align: center;
    width: 100%;
}

.quiz-title {
    font-size: 2rem;
    font-weight: 700;
    margin-bottom: 15px;
}

.quiz-description {
    font-size: 1.1rem;
    margin-bottom: 20px;
}

.quiz-info {
    display: flex;
    justify-content: center;
    gap: 30px;
    font-size: 1rem;
    flex-wrap: wrap;
}

.quiz-info span {
    color: white;
    font-weight: 600;
}

.quiz-content {
    padding: 30px;
    width: 100%;
}

.instructions-card {
    background-color: #fff3cd;
    border: 1px solid #ffeaa7;
    padding: 20px;
    margin-bottom: 30px;
    width: 100%;
}

.instructions-card .icon {
    color: #856404;
    font-size: 1.2rem;
    margin-right: 10px;
}

.question-container {
    background: white;
    border: 2px solid var(--primary);
    padding: 30px;
    margin-bottom: 30px;
    width: 100%;
}

.question-number {
    color: var(--primary);
    font-weight: 700;
    font-size: 1rem;
    margin-bottom: 15px;
    text-transform: uppercase;
}

.question-text {
    font-size: 1.3rem;
    font-weight: 600;
    color: var(--secondary);
    margin-bottom: 25px;
    line-height: 1.5;
}

.answer-options {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
    width: 100%;
}

.answer-option {
    background: white;
    border: 2px solid #ddd;
    padding: 20px;
    cursor: pointer;
    display: flex;
    align-items: center;
    min-height: 70px;
    width: 100%;
}

.answer-option:hover {
    border-color: var(--primary);
    background-color: #f0f9ff;
}

.answer-option.selected {
    border-color: var(--primary);
    background-color: #e6f7ff;
}

.answer-option input[type="radio"] {
    margin-right: 15px;
    accent-color: var(--primary);
    transform: scale(1.2);
}

.option-label {
    font-weight: 700;
    color: var(--primary);
    margin-right: 15px;
    font-size: 1.1rem;
    min-width: 30px;
}

.option-text {
    color: var(--secondary);
    font-size: 1.1rem;
    line-height: 1.4;
    word-wrap: break-word;
}

.submit-section {
    background: white;
    padding: 40px 20px;
    text-align: center;
    border-top: 3px solid var(--primary);
    width: 100vw;
    margin: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 20px;
}

.btn-submit-quiz {
    background-color: var(--primary);
    color: white;
    padding: 15px 50px;
    border: none;
    font-size: 1.3rem;
    font-weight: 700;
    cursor: pointer;
    margin: 0;
    height: 55px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    border-radius: 5px;
    transition: all 0.3s ease;
}

.btn-submit-quiz:hover {
    background-color: var(--primary-dark);
}

.btn-back {
    background-color: #6c757d;
    color: white;
    padding: 15px 35px;
    border: none;
    font-size: 1.1rem;
    font-weight: 600;
    cursor: pointer;
    margin: 0;
    text-decoration: none;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    height: 55px;
    border-radius: 5px;
    transition: all 0.3s ease;
}

.btn-back:hover {
    background-color: #5a6268;
    color: white;
    text-decoration: none;
}

.error-panel {
    background-color: #f8d7da;
    color: #721c24;
    padding: 25px;
    border: 1px solid #f5c6cb;
    margin-bottom: 20px;
    text-align: center;
    width: 100%;
    margin-left: auto;
    margin-right: auto;
}

.error-panel i {
    font-size: 1.2rem;
    margin-right: 10px;
}

.results-panel {
    background: white;
    padding: 50px;
    text-align: center;
    border: 2px solid var(--primary);
    width: 100%;
}

.score-circle {
    width: 180px;
    height: 180px;
    border-radius: 50%;
    background-color: var(--success);
    color: white;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 3rem;
    font-weight: 800;
    margin: 0 auto 40px;
}

.score-circle.failed {
    background-color: var(--danger);
}

.results-title {
    font-size: 2.5rem;
    margin-bottom: 30px;
    color: var(--secondary);
    font-weight: 700;
}

.results-details {
    display: flex;
    justify-content: center;
    gap: 50px;
    margin: 40px 0;
}

.result-stat {
    text-align: center;
    padding: 30px;
    background-color: var(--gray);
    width: 150px;
}

.result-stat .number {
    font-size: 2.5rem;
    font-weight: 800;
    color: var(--primary);
    margin-bottom: 10px;
}

.result-stat .label {
    color: var(--text-muted);
    font-size: 1rem;
    font-weight: 600;
}

.quiz-progress {
    background: #e9ecef;
    height: 8px;
    margin: 25px 0;
    overflow: hidden;
    width: 100%;
}

.quiz-progress-bar {
    background-color: var(--primary);
    height: 100%;
    transition: width 0.3s ease;
}

/* Results Buttons Alignment */
.results-buttons {
    margin-top: 40px;
    display: flex;
    justify-content: center;
    align-items: center;
    gap: 20px;
    flex-wrap: wrap;
}

.results-buttons .btn-back,
.results-buttons .btn-submit-quiz {
    height: 55px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    padding: 15px 35px;
    font-size: 1.1rem;
    font-weight: 600;
    border: none;
    cursor: pointer;
    text-decoration: none;
    border-radius: 5px;
    transition: all 0.3s ease;
}

.results-buttons .btn-back {
    background-color: #6c757d;
    color: white;
}

.results-buttons .btn-back:hover {
    background-color: #5a6268;
    color: white;
    text-decoration: none;
}

.results-buttons .btn-submit-quiz {
    background-color: var(--primary);
    color: white;
}

.results-buttons .btn-submit-quiz:hover {
    background-color: var(--primary-dark);
}

/* Mobile Responsive */
@media (max-width: 768px) {
    .quiz-container {
        padding: 15px;
    }
    
    .quiz-header {
        padding: 25px 15px;
    }
    
    .quiz-title {
        font-size: 1.6rem;
    }
    
    .quiz-info {
        flex-direction: column;
        gap: 10px;
    }
    
    .quiz-content {
        padding: 20px 15px;
    }
    
    .question-container {
        padding: 20px;
    }
    
    .answer-options {
        grid-template-columns: 1fr;
        gap: 15px;
    }
    
    .answer-option {
        padding: 15px;
        min-height: 60px;
    }
    
    .submit-section {
        padding: 30px 15px;
    }
    
    .results-details {
        flex-direction: column;
        gap: 20px;
        align-items: center;
    }
    
    .result-stat {
        width: 120px;
        padding: 20px;
    }
    
    .btn-submit-quiz {
        padding: 15px 30px;
        font-size: 1.1rem;
    }
    
    .results-buttons {
        flex-direction: column;
        gap: 15px;
    }
    
    .results-buttons .btn-back,
    .results-buttons .btn-submit-quiz {
        width: 100%;
        max-width: 250px;
    }
}


    </style>
    
    <script>
        function selectAnswer(questionId, element) {
            // Remove selected class from all options for this question
            const questionContainer = element.closest('.question-container');
            const allOptions = questionContainer.querySelectorAll('.answer-option');
            allOptions.forEach(option => option.classList.remove('selected'));

            // Add selected class to clicked option
            element.classList.add('selected');

            // Check the radio button
            const radio = element.querySelector('input[type="radio"]');
            radio.checked = true;

            // Update progress
            updateProgress();
        }

        function updateProgress() {
            const totalQuestions = document.querySelectorAll('.question-container').length;
            const answeredQuestions = document.querySelectorAll('.answer-option.selected').length;
            const progressPercentage = (answeredQuestions / totalQuestions) * 100;

            const progressBar = document.querySelector('.quiz-progress-bar');
            if (progressBar) {
                progressBar.style.width = progressPercentage + '%';
            }
        }

        function validateQuiz() {
            const questions = document.querySelectorAll('.question-container');
            let allAnswered = true;
            let unansweredCount = 0;

            questions.forEach((question, index) => {
                const radios = question.querySelectorAll('input[type="radio"]');
                let answered = false;

                radios.forEach(radio => {
                    if (radio.checked) answered = true;
                });

                if (!answered) {
                    allAnswered = false;
                    unansweredCount++;
                    question.style.border = '3px solid var(--danger)';
                    question.style.animation = 'shake 0.5s';
                } else {
                    question.style.border = '';
                    question.style.animation = '';
                }
            });

            if (!allAnswered) {
                alert(`Please answer all questions before submitting. You have ${unansweredCount} unanswered question(s).`);
                // Scroll to first unanswered question
                const firstUnanswered = document.querySelector('.question-container[style*="border: 3px solid"]');
                if (firstUnanswered) {
                    firstUnanswered.scrollIntoView({ behavior: 'smooth', block: 'center' });
                }
                return false;
            }

            return confirm('🎯 Are you sure you want to submit your quiz?\n\nThis action cannot be undone and your answers will be final.');
        }

        // Add shake animation
        const style = document.createElement('style');
        style.textContent = `
            @keyframes shake {
                0%, 100% { transform: translateX(0); }
                25% { transform: translateX(-5px); }
                75% { transform: translateX(5px); }
            }
        `;
        document.head.appendChild(style);

        // Initialize progress on page load
        document.addEventListener('DOMContentLoaded', function () {
            updateProgress();
        });
    </script>
</head>

<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
        
        <div class="quiz-container">
            <!-- Error Panel -->
            <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="error-panel">
                <i class="fas fa-exclamation-triangle"></i>
                <strong>Error:</strong> <asp:Label ID="lblError" runat="server"></asp:Label>
            </asp:Panel>
            
            <!-- Quiz Taking Panel -->
            <asp:Panel ID="pnlQuizTaking" runat="server">
                <div class="quiz-card">
                    <!-- Quiz Header -->
                    <div class="quiz-header">
                        <h1 class="quiz-title">
                            <i class="fas fa-clipboard-check"></i>
                            <asp:Label ID="lblQuizTitle" runat="server" Text="Quiz Assessment"></asp:Label>
                        </h1>
                        <p class="quiz-description">
                            <asp:Label ID="lblQuizDescription" runat="server" Text="Test your knowledge and understanding"></asp:Label>
                        </p>
                        <div class="quiz-info">
                            <span><i class="fas fa-question-circle"></i> <asp:Label ID="lblTotalQuestions" runat="server" Text="0"></asp:Label> Questions</span>
                            <span><i class="fas fa-target"></i> <asp:Label ID="lblPassingScore" runat="server" Text="70"></asp:Label>% to Pass</span>
                            <span><i class="fas fa-clock"></i> No Time Limit</span>
                        </div>
                    </div>
                    
                    <div class="quiz-content">
                        <!-- Instructions -->
                        <div class="instructions-card">
                            <i class="fas fa-info-circle icon"></i>
                            <strong>Instructions:</strong> Read each question carefully and select the best answer. You must answer all questions before submitting. Once submitted, you cannot change your answers.
                        </div>
                        
                        <!-- Progress Bar -->
                        <div class="quiz-progress">
                            <div class="quiz-progress-bar" style="width: 0%;"></div>
                        </div>
                        
                        <!-- Questions -->
                        <div class="quiz-questions">
                           <asp:Repeater ID="rptQuestions" runat="server">
                    <ItemTemplate>
                        <div class="question-container">
                            <div class="question-number">Question <%# Container.ItemIndex + 1 %></div>
                            <div class="question-text"><%# Eval("QuestionText") %></div>
                            <div class="answer-options">
                                <div class="answer-option">
                                    <input type="radio" name="question_<%# Eval("QuestionID") %>" value="A" />
                                    <span class="option-label">A)</span>
                                    <span class="option-text"><%# Server.HtmlEncode(Eval("OptionA").ToString()) %></span>
                                </div>
                                <div class="answer-option">
                                    <input type="radio" name="question_<%# Eval("QuestionID") %>" value="B" />
                                    <span class="option-label">B)</span>
                                    <span class="option-text"><%# Server.HtmlEncode(Eval("OptionB").ToString()) %></span>
                                </div>
                                <div class="answer-option">
                                    <input type="radio" name="question_<%# Eval("QuestionID") %>" value="C" />
                                    <span class="option-label">C)</span>
                                    <span class="option-text"><%# Server.HtmlEncode(Eval("OptionC").ToString()) %></span>
                                </div>
                                <div class="answer-option">
                                    <input type="radio" name="question_<%# Eval("QuestionID") %>" value="D" />
                                    <span class="option-label">D)</span>
                                    <span class="option-text"><%# Server.HtmlEncode(Eval("OptionD").ToString()) %></span>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                        </div>
                    </div>
                </div>
                
                <!-- Submit Section -->
                <div class="submit-section">
                    <a href="Student - Courses.aspx" class="btn-back">
                        <i class="fas fa-arrow-left"></i> Back to Courses
                    </a>
                    <asp:Button ID="btnSubmitQuiz" runat="server" CssClass="btn-submit-quiz" 
                        Text="Submit Quiz" OnClick="btnSubmitQuiz_Click" 
                        OnClientClick="return validateQuiz();" />
                </div>
            </asp:Panel>
            
            <!-- Results Panel -->
            <asp:Panel ID="pnlResults" runat="server" Visible="false">
                <div class="quiz-card">
                    <div class="results-panel">
                        <div class="score-circle">
                            <asp:Label ID="lblScore" runat="server" Text="0"></asp:Label>%
                        </div>
                        
                        <h2 class="results-title">
                            <asp:Label ID="lblPassStatus" runat="server" Text="Quiz Completed"></asp:Label>
                        </h2>
                        
                        <div class="results-details">
                            <div class="result-stat">
                                <div class="number"><asp:Label ID="lblCorrectAnswers" runat="server" Text="0"></asp:Label></div>
                                <div class="label">Correct</div>
                            </div>
                            <div class="result-stat">
                                <div class="number"><asp:Label ID="lblTotalQuestionsResult" runat="server" Text="0"></asp:Label></div>
                                <div class="label">Total</div>
                            </div>
                            <div class="result-stat">
                                <div class="number"><asp:Label ID="lblScore2" runat="server" Text="0"></asp:Label>%</div>
                                <div class="label">Score</div>
                            </div>
                        </div>
                        
                        <div class="results-buttons">
                            <a href="Student - Courses.aspx" class="btn-back">
                                <i class="fas fa-arrow-left"></i> Back to Courses
                            </a>
                            <asp:Button ID="btnRetakeQuiz" runat="server" CssClass="btn-submit-quiz" 
                                Text="Retake Quiz" OnClick="btnRetakeQuiz_Click" />
                        </div>
                    </div>
                </div>
            </asp:Panel>
        </div>
    </form>
</body>
</html>