using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Student
{
    public partial class QuizTaking : System.Web.UI.Page
    {
        string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
        private int courseId;
        private int studentId;
        private int quizId;
        public int TotalQuestions { get; set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["username"] == null)
            {
                Response.Redirect("Student - Login.aspx");
                return;
            }

            studentId = Convert.ToInt32(Session["studentId"]);

            // Get CourseID from query string
            if (Request.QueryString["courseId"] != null && int.TryParse(Request.QueryString["courseId"], out courseId))
            {
                if (!IsPostBack)
                {
                    CheckCourseCompletion();
                    LoadQuiz();
                }
            }
            else
            {
                ShowError("Course ID is required to access this quiz.");
                Response.Redirect("Student - Courses.aspx");
            }
        }

        private void CheckCourseCompletion()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Check if student completed the course (100% progress)
                    string sql = "SELECT Progress FROM CourseEnrollment WHERE StudentID = @StudentID AND CourseID = @CourseID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    object result = cmd.ExecuteScalar();

                    if (result == null)
                    {
                        ShowError("You are not enrolled in this course.");
                        return;
                    }

                    int progress = Convert.ToInt32(result);
                    if (progress < 100)
                    {
                        ShowError("You must complete all course lessons before taking the quiz.");
                        return;
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error checking course completion: " + ex.Message);
            }
        }

        private void LoadQuiz()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Get quiz information
                    string quizSql = "SELECT QuizID, Title, Description, PassingScore FROM QuizStudents WHERE CourseID = @CourseID";
                    SqlCommand quizCmd = new SqlCommand(quizSql, conn);
                    quizCmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    SqlDataReader quizReader = quizCmd.ExecuteReader();

                    if (quizReader.Read())
                    {
                        quizId = Convert.ToInt32(quizReader["QuizID"]);
                        lblQuizTitle.Text = quizReader["Title"].ToString();
                        lblQuizDescription.Text = quizReader["Description"].ToString();
                        lblPassingScore.Text = quizReader["PassingScore"].ToString();

                        // Store quizId for later use
                        ViewState["QuizID"] = quizId;
                    }
                    else
                    {
                        ShowError("Quiz not found for this course.");
                        return;
                    }
                    quizReader.Close();

                    // Get questions - UPDATED TO FILTER OUT NULL VALUES
                    string questionsSql = @"SELECT QuestionID, QuestionText, OptionA, OptionB, OptionC, OptionD, 
                                          CorrectAnswer, QuestionOrder 
                                          FROM QuizQuestion 
                                          WHERE QuizID = @QuizID 
                                          AND QuestionText IS NOT NULL 
                                          AND OptionA IS NOT NULL 
                                          AND OptionB IS NOT NULL 
                                          AND OptionC IS NOT NULL 
                                          AND OptionD IS NOT NULL
                                          AND LTRIM(RTRIM(QuestionText)) != ''
                                          AND LTRIM(RTRIM(OptionA)) != ''
                                          AND LTRIM(RTRIM(OptionB)) != ''
                                          AND LTRIM(RTRIM(OptionC)) != ''
                                          AND LTRIM(RTRIM(OptionD)) != ''
                                          ORDER BY QuestionOrder";

                    SqlCommand questionsCmd = new SqlCommand(questionsSql, conn);
                    questionsCmd.Parameters.AddWithValue("@QuizID", quizId);

                    SqlDataAdapter adapter = new SqlDataAdapter(questionsCmd);
                    DataTable questionsTable = new DataTable();
                    adapter.Fill(questionsTable);

                    if (questionsTable.Rows.Count > 0)
                    {
                        TotalQuestions = questionsTable.Rows.Count;
                        lblTotalQuestions.Text = TotalQuestions.ToString();

                        // Debug: Log question data
                        foreach (DataRow row in questionsTable.Rows)
                        {
                            System.Diagnostics.Debug.WriteLine($"Question: {row["QuestionText"]}, OptionA: {row["OptionA"]}, OptionB: {row["OptionB"]}");
                        }

                        // Bind questions to repeater
                        rptQuestions.DataSource = questionsTable;
                        rptQuestions.DataBind();
                    }
                    else
                    {
                        ShowError("No valid questions found for this quiz. Please contact your instructor.");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading quiz: " + ex.Message);
                System.Diagnostics.Debug.WriteLine("Quiz loading error: " + ex.Message);
            }
        }

        protected void btnSubmitQuiz_Click(object sender, EventArgs e)
        {
            try
            {
                quizId = (int)ViewState["QuizID"];

                // Get all questions and correct answers directly
                DataTable questionsTable = new DataTable();
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = @"SELECT QuestionID, CorrectAnswer 
                                 FROM QuizQuestion 
                                 WHERE QuizID = @QuizID 
                                 AND QuestionText IS NOT NULL 
                                 AND OptionA IS NOT NULL 
                                 AND OptionB IS NOT NULL 
                                 AND OptionC IS NOT NULL 
                                 AND OptionD IS NOT NULL
                                 ORDER BY QuestionOrder";

                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@QuizID", quizId);

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    adapter.Fill(questionsTable);
                }

                if (questionsTable.Rows.Count == 0)
                {
                    ShowError("Error retrieving quiz questions.");
                    return;
                }

                // Check if all questions are answered
                bool allAnswered = true;
                foreach (DataRow row in questionsTable.Rows)
                {
                    string questionId = row["QuestionID"].ToString();
                    string selectedAnswer = Request.Form["question_" + questionId];

                    if (string.IsNullOrEmpty(selectedAnswer))
                    {
                        allAnswered = false;
                        break;
                    }
                }

                if (!allAnswered)
                {
                    ShowError("Please answer all questions before submitting.");
                    return;
                }

                // Calculate score
                int correctAnswers = 0;
                int totalQuestions = questionsTable.Rows.Count;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Create quiz attempt
                    string insertAttemptSql = @"INSERT INTO QuizAttempt (StudentID, QuizID, Score, IsPassed, AttemptDate) 
                                              OUTPUT INSERTED.AttemptID 
                                              VALUES (@StudentID, @QuizID, @Score, @IsPassed, @AttemptDate)";

                    SqlCommand attemptCmd = new SqlCommand(insertAttemptSql, conn);
                    attemptCmd.Parameters.AddWithValue("@StudentID", studentId);
                    attemptCmd.Parameters.AddWithValue("@QuizID", quizId);
                    attemptCmd.Parameters.AddWithValue("@Score", 0); // Will update later
                    attemptCmd.Parameters.AddWithValue("@IsPassed", false); // Will update later
                    attemptCmd.Parameters.AddWithValue("@AttemptDate", DateTime.Now);

                    int attemptId = (int)attemptCmd.ExecuteScalar();

                    // Check each answer and insert into QuizAnswer table
                    foreach (DataRow row in questionsTable.Rows)
                    {
                        string questionId = row["QuestionID"].ToString();
                        string correctAnswer = row["CorrectAnswer"].ToString();
                        string selectedAnswer = Request.Form["question_" + questionId];

                        bool isCorrect = selectedAnswer.Equals(correctAnswer, StringComparison.OrdinalIgnoreCase);
                        if (isCorrect)
                        {
                            correctAnswers++;
                        }

                        // Insert answer record
                        string insertAnswerSql = @"INSERT INTO QuizAnswer (AttemptID, QuestionID, SelectedAnswer, IsCorrect) 
                                                 VALUES (@AttemptID, @QuestionID, @SelectedAnswer, @IsCorrect)";

                        SqlCommand answerCmd = new SqlCommand(insertAnswerSql, conn);
                        answerCmd.Parameters.AddWithValue("@AttemptID", attemptId);
                        answerCmd.Parameters.AddWithValue("@QuestionID", Convert.ToInt32(questionId));
                        answerCmd.Parameters.AddWithValue("@SelectedAnswer", selectedAnswer);
                        answerCmd.Parameters.AddWithValue("@IsCorrect", isCorrect);

                        answerCmd.ExecuteNonQuery();
                    }

                    // Calculate final score and pass/fail
                    int scorePercentage = (correctAnswers * 100) / totalQuestions;
                    int passingScore = GetPassingScore();
                    bool isPassed = scorePercentage >= passingScore;

                    // Update attempt with final score
                    string updateAttemptSql = "UPDATE QuizAttempt SET Score = @Score, IsPassed = @IsPassed WHERE AttemptID = @AttemptID";
                    SqlCommand updateCmd = new SqlCommand(updateAttemptSql, conn);
                    updateCmd.Parameters.AddWithValue("@Score", scorePercentage);
                    updateCmd.Parameters.AddWithValue("@IsPassed", isPassed);
                    updateCmd.Parameters.AddWithValue("@AttemptID", attemptId);

                    updateCmd.ExecuteNonQuery();

                    // Show results instead of redirecting
                    ShowResults(scorePercentage, correctAnswers, totalQuestions, isPassed);
                }
            }
            catch (Exception ex)
            {
                ShowError("Error submitting quiz: " + ex.Message);
                System.Diagnostics.Debug.WriteLine("Quiz submission error: " + ex.Message);
            }
        }

        private void ShowResults(int score, int correctAnswers, int totalQuestions, bool isPassed)
        {
            // Hide quiz taking section, show results
            pnlQuizTaking.Visible = false;
            pnlResults.Visible = true;

            // Set score and status
            lblScore.Text = score.ToString();
            lblScore2.Text = score.ToString(); // Second score label in results
            lblCorrectAnswers.Text = correctAnswers.ToString();
            lblTotalQuestionsResult.Text = totalQuestions.ToString();

            if (isPassed)
            {
                lblPassStatus.Text = "🎉 Congratulations! You Passed!";
                lblPassStatus.ForeColor = System.Drawing.Color.Green;
                // Check for quiz badge
                CheckAndCreateQuizBadge(score, isPassed);

                // Show badge notification
                if (Session["NewQuizBadgeEarned"] != null)
                {
                    string badgeName = Session["NewQuizBadgeEarned"].ToString();
                    lblPassStatus.Text += $"<br/><br/>🏆 <strong>BONUS!</strong> You earned: '{badgeName}'<br/><a href='Student - QuizBadge.aspx' style='color: #40E0D0;'>→ View Quiz Badges</a>";
                    Session["NewQuizBadgeEarned"] = null;
                }
            }
            else
            {
                lblPassStatus.Text = "❌ Sorry, You Did Not Pass";
                lblPassStatus.ForeColor = System.Drawing.Color.Red;

                // Add failed class to score circle
                ClientScript.RegisterStartupScript(this.GetType(), "failedScore",
                    "document.querySelector('.score-circle').classList.add('failed');", true);
            }
        }

        protected void btnRetakeQuiz_Click(object sender, EventArgs e)
        {
            // Simply reload the page to retake quiz
            Response.Redirect(Request.RawUrl);
        }

        private int GetPassingScore()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = @"SELECT PassingScore FROM QuizStudents WHERE QuizID = @QuizID
                                 UNION
                                 SELECT PassingScore FROM Quiz WHERE QuizID = @QuizID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@QuizID", quizId);

                    conn.Open();
                    object result = cmd.ExecuteScalar();
                    return result != null ? Convert.ToInt32(result) : 70;
                }
            }
            catch
            {
                return 70; // Default passing score
            }
        }

        private void ShowError(string message)
        {
            pnlError.Visible = true;
            pnlQuizTaking.Visible = false;
            pnlResults.Visible = false;
            lblError.Text = message;
        }

        private void CheckAndCreateQuizBadge(int scorePercentage, bool isPassed)
        {
            if (!isPassed) return; // Only create badge if quiz is passed

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Check if badge already exists
                    string checkBadgeSql = "SELECT COUNT(*) FROM QuizBadge WHERE StudentID = @StudentID AND QuizID = @QuizID";
                    SqlCommand checkCmd = new SqlCommand(checkBadgeSql, conn);
                    checkCmd.Parameters.AddWithValue("@StudentID", studentId);
                    checkCmd.Parameters.AddWithValue("@QuizID", quizId);

                    int existingBadges = (int)checkCmd.ExecuteScalar();

                    if (existingBadges == 0) // No badge exists yet
                    {
                        // Get course info
                        string getInfoSql = @"
                    SELECT c.Title as CourseTitle, qs.Title as QuizTitle, qs.PassingScore
                    FROM QuizStudents qs
                    INNER JOIN Courses c ON qs.CourseID = c.CourseID
                    WHERE qs.QuizID = @QuizID";

                        SqlCommand infoCmd = new SqlCommand(getInfoSql, conn);
                        infoCmd.Parameters.AddWithValue("@QuizID", quizId);
                        SqlDataReader reader = infoCmd.ExecuteReader();

                        if (reader.Read())
                        {
                            string courseTitle = reader["CourseTitle"].ToString();
                            string quizTitle = reader["QuizTitle"].ToString();
                            int passingScore = Convert.ToInt32(reader["PassingScore"]);
                            reader.Close();

                            // Create badge
                            string badgeName = $"{courseTitle} - Quiz Master";
                            string badgeDescription = $"Successfully passed '{quizTitle}' with {scorePercentage}% score!";

                            string insertBadgeSql = @"
                        INSERT INTO QuizBadge (StudentID, QuizID, CourseID, BadgeName, BadgeDescription, Score)
                        VALUES (@StudentID, @QuizID, @CourseID, @BadgeName, @BadgeDescription, @Score)";

                            SqlCommand insertCmd = new SqlCommand(insertBadgeSql, conn);
                            insertCmd.Parameters.AddWithValue("@StudentID", studentId);
                            insertCmd.Parameters.AddWithValue("@QuizID", quizId);
                            insertCmd.Parameters.AddWithValue("@CourseID", courseId);
                            insertCmd.Parameters.AddWithValue("@BadgeName", badgeName);
                            insertCmd.Parameters.AddWithValue("@BadgeDescription", badgeDescription);
                            insertCmd.Parameters.AddWithValue("@Score", scorePercentage);

                            insertCmd.ExecuteNonQuery();
                            Session["NewQuizBadgeEarned"] = badgeName;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error creating quiz badge: " + ex.Message);
            }
        }
    }
}