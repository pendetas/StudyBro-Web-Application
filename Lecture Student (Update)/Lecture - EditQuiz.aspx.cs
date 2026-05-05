using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Lecture_Student__Update_
{
    public partial class Lecture___EditQuiz : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
        private int lecturerId;
        private int quizId;

        // Simple class to hold question data - marked as Serializable for ViewState
        [Serializable]
        public class Question
        {
            public int QuestionID { get; set; } = 0; // 0 for new questions
            public string QuestionText { get; set; } = "";
            public string OptionA { get; set; } = "";
            public string OptionB { get; set; } = "";
            public string OptionC { get; set; } = "";
            public string OptionD { get; set; } = "";
            public string CorrectAnswer { get; set; } = "A";
            public int QuestionOrder { get; set; } = 0;
            public bool IsDeleted { get; set; } = false; // Track deletions for existing questions
        }

        // Store questions in ViewState - using a more robust approach
        private List<Question> Questions
        {
            get
            {
                if (ViewState["Questions"] == null)
                    ViewState["Questions"] = new List<Question>();
                return (List<Question>)ViewState["Questions"];
            }
            set
            {
                ViewState["Questions"] = value;
                hfQuestionCount.Value = value.Count.ToString();
                UpdateEmptyState();
            }
        }

        private int QuestionCount
        {
            get
            {
                return Questions.Count;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Check if user is logged in
                if (Session["username"] == null)
                {
                    Response.Redirect("Lecture - Login.aspx");
                    return;
                }

                lecturerId = GetLecturerIdFromSession();
                if (lecturerId == 0)
                {
                    ShowError("Unable to identify lecturer. Please log in again.");
                    return;
                }

                // Get quiz ID from query string
                if (!int.TryParse(Request.QueryString["id"], out quizId) || quizId <= 0)
                {
                    ShowError("Invalid quiz ID.");
                    return;
                }

                hfQuizId.Value = quizId.ToString();

                LoadCourses();
                LoadQuizData();
            }
            else
            {
                lecturerId = GetLecturerIdFromSession();
                quizId = int.TryParse(hfQuizId.Value, out int id) ? id : 0;

                // Save current form data to ViewState before rebuilding controls
                SaveCurrentQuestionsFromForm();

                // Rebuild the question controls based on ViewState data
                RebuildQuestionControls();
            }
        }

        private void SaveCurrentQuestionsFromForm()
        {
            // Only save if we have questions in ViewState (to avoid overwriting on first postback)
            if (Questions.Count > 0)
            {
                var questions = Questions;
                for (int i = 0; i < questions.Count; i++)
                {
                    HiddenField hfQuestionId = FindControlByID($"hfQuestionId_{i}") as HiddenField;
                    TextBox txtQuestion = FindControlByID($"txtQuestion_{i}") as TextBox;
                    TextBox txtOptionA = FindControlByID($"txtOptionA_{i}") as TextBox;
                    TextBox txtOptionB = FindControlByID($"txtOptionB_{i}") as TextBox;
                    TextBox txtOptionC = FindControlByID($"txtOptionC_{i}") as TextBox;
                    TextBox txtOptionD = FindControlByID($"txtOptionD_{i}") as TextBox;
                    DropDownList ddlCorrect = FindControlByID($"ddlCorrect_{i}") as DropDownList;

                    if (hfQuestionId != null) questions[i].QuestionID = int.TryParse(hfQuestionId.Value, out int qId) ? qId : 0;
                    if (txtQuestion != null) questions[i].QuestionText = txtQuestion.Text.Trim();
                    if (txtOptionA != null) questions[i].OptionA = txtOptionA.Text.Trim();
                    if (txtOptionB != null) questions[i].OptionB = txtOptionB.Text.Trim();
                    if (txtOptionC != null) questions[i].OptionC = txtOptionC.Text.Trim();
                    if (txtOptionD != null) questions[i].OptionD = txtOptionD.Text.Trim();
                    if (ddlCorrect != null) questions[i].CorrectAnswer = ddlCorrect.SelectedValue;
                    questions[i].QuestionOrder = i + 1;
                }
                Questions = questions; // Update ViewState
            }
        }

        private int GetLecturerIdFromSession()
        {
            try
            {
                string username = Session["username"].ToString();
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT UserId FROM UserTable WHERE Username = @username AND UserType = 'Lecturer'";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@username", username);

                    conn.Open();
                    object result = cmd.ExecuteScalar();
                    return result != null ? Convert.ToInt32(result) : 0;
                }
            }
            catch
            {
                return 0;
            }
        }

        private void LoadCourses()
        {
            try
            {
                ddlCourses.Items.Clear();
                ddlCourses.Items.Add(new ListItem("-- Select a Course --", "0"));

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT CourseID, Title FROM Courses WHERE LecturerID = @lecturerId ORDER BY Title";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@lecturerId", lecturerId);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    while (reader.Read())
                    {
                        ddlCourses.Items.Add(new ListItem(
                            reader["Title"].ToString(),
                            reader["CourseID"].ToString()
                        ));
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading courses: " + ex.Message);
            }
        }

        private void LoadQuizData()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Load quiz basic information with CORRECT attempt count from QuizAttempt table
                    string quizSql = @"
                        SELECT q.QuizID, q.Title, q.Description, q.PassingScore, 
                               c.CourseID, c.Title as CourseTitle,
                               ISNULL((SELECT COUNT(*) FROM QuizAttempt WHERE QuizID = q.QuizID), 0) as AttemptCount
                        FROM QuizStudents q
                        INNER JOIN Courses c ON q.CourseID = c.CourseID
                        WHERE q.QuizID = @quizId AND c.LecturerID = @lecturerId";

                    SqlCommand quizCmd = new SqlCommand(quizSql, conn);
                    quizCmd.Parameters.AddWithValue("@quizId", quizId);
                    quizCmd.Parameters.AddWithValue("@lecturerId", lecturerId);

                    conn.Open();
                    SqlDataReader quizReader = quizCmd.ExecuteReader();

                    if (quizReader.Read())
                    {
                        // Fill quiz information
                        lblQuizId.Text = quizReader["QuizID"].ToString();
                        txtQuizTitle.Text = quizReader["Title"].ToString();
                        txtQuizDescription.Text = quizReader["Description"].ToString();
                        txtPassingScore.Text = quizReader["PassingScore"].ToString();
                        lblCurrentCourse.Text = quizReader["CourseTitle"].ToString();
                        lblCreatedDate.Text = "N/A"; // Set default since CreatedDate column doesn't exist
                        lblAttemptCount.Text = quizReader["AttemptCount"].ToString();

                        // Set selected course
                        ddlCourses.SelectedValue = quizReader["CourseID"].ToString();

                        int attemptCount = Convert.ToInt32(quizReader["AttemptCount"]);
                        if (attemptCount > 0)
                        {
                            ShowWarning($"This quiz has {attemptCount} student attempt(s). Quiz cannot be modified.");

                            // Disable form controls when quiz has been attempted
                            DisableFormControls();
                        }
                    }
                    else
                    {
                        ShowError("Quiz not found or you don't have permission to edit it.");
                        return;
                    }

                    quizReader.Close();

                    // Load questions
                    string questionsSql = @"
                        SELECT QuestionID, QuestionText, OptionA, OptionB, OptionC, OptionD, 
                               CorrectAnswer, QuestionOrder
                        FROM QuizQuestion
                        WHERE QuizID = @quizId
                        ORDER BY QuestionOrder";

                    SqlCommand questionsCmd = new SqlCommand(questionsSql, conn);
                    questionsCmd.Parameters.AddWithValue("@quizId", quizId);

                    SqlDataReader questionsReader = questionsCmd.ExecuteReader();

                    var questions = new List<Question>();
                    while (questionsReader.Read())
                    {
                        questions.Add(new Question
                        {
                            QuestionID = Convert.ToInt32(questionsReader["QuestionID"]),
                            QuestionText = questionsReader["QuestionText"].ToString(),
                            OptionA = questionsReader["OptionA"].ToString(),
                            OptionB = questionsReader["OptionB"].ToString(),
                            OptionC = questionsReader["OptionC"].ToString(),
                            OptionD = questionsReader["OptionD"].ToString(),
                            CorrectAnswer = questionsReader["CorrectAnswer"].ToString(),
                            QuestionOrder = Convert.ToInt32(questionsReader["QuestionOrder"])
                        });
                    }

                    Questions = questions; // Store in ViewState
                    RebuildQuestionControls();
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading quiz data: " + ex.Message);
            }
        }

        protected void btnAddQuestion_Click(object sender, EventArgs e)
        {
            try
            {
                // Check if quiz has been attempted before allowing changes
                if (IsQuizAttempted())
                {
                    ShowError("Cannot add questions. Quiz has been attempted by students.");
                    return;
                }

                // Save current form data first
                SaveCurrentQuestionsFromForm();

                // Add a new question
                var questions = Questions;
                questions.Add(new Question());
                Questions = questions;

                // Rebuild controls with all questions including the new one
                RebuildQuestionControls();

                HideMessages();
            }
            catch (Exception ex)
            {
                ShowError("Error adding question: " + ex.Message);
            }
        }

        protected void btnRemoveQuestion_Click(object sender, EventArgs e)
        {
            try
            {
                // Check if quiz has been attempted before allowing changes
                if (IsQuizAttempted())
                {
                    ShowError("Cannot remove questions. Quiz has been attempted by students.");
                    return;
                }

                Button btn = (Button)sender;
                int questionIndex = Convert.ToInt32(btn.CommandArgument);

                // Save current form data first
                SaveCurrentQuestionsFromForm();

                // Remove the specified question
                var questions = Questions;
                if (questionIndex >= 0 && questionIndex < questions.Count)
                {
                    questions.RemoveAt(questionIndex);
                    Questions = questions;
                }

                // Rebuild controls with remaining questions
                RebuildQuestionControls();

                HideMessages();
            }
            catch (Exception ex)
            {
                ShowError("Error removing question: " + ex.Message);
            }
        }

        private void RebuildQuestionControls()
        {
            phQuestions.Controls.Clear();

            var questions = Questions;
            for (int i = 0; i < questions.Count; i++)
            {
                CreateQuestionControl(i, questions[i]);
            }

            UpdateEmptyState();
        }

        private void CreateQuestionControl(int index, Question question)
        {
            // Check if quiz has been attempted
            bool isQuizAttempted = IsQuizAttempted();

            // Main container
            Panel questionPanel = new Panel();
            questionPanel.CssClass = "question-item";

            // Header with question number and remove button
            Panel headerPanel = new Panel();
            headerPanel.CssClass = "question-header";

            Label lblNumber = new Label();
            lblNumber.Text = $"Question {index + 1}";
            if (question.QuestionID > 0)
            {
                lblNumber.Text += $" (ID: {question.QuestionID})";
            }
            lblNumber.CssClass = "question-number";

            Button btnRemove = new Button();
            btnRemove.Text = "Remove";
            btnRemove.CssClass = "btn-remove";
            btnRemove.CommandArgument = index.ToString();
            btnRemove.Click += btnRemoveQuestion_Click;
            btnRemove.OnClientClick = $"return confirmDelete({index + 1});";

            // Disable remove button if quiz has been attempted
            if (isQuizAttempted)
            {
                btnRemove.Enabled = false;
                btnRemove.CssClass += " disabled";
                btnRemove.ToolTip = "Cannot remove - quiz has been attempted by students";
            }

            headerPanel.Controls.Add(lblNumber);
            headerPanel.Controls.Add(btnRemove);

            // Hidden field to store question ID
            HiddenField hfQuestionId = new HiddenField();
            hfQuestionId.ID = $"hfQuestionId_{index}";
            hfQuestionId.Value = question.QuestionID.ToString();

            // Question text
            Panel questionTextPanel = new Panel();
            questionTextPanel.CssClass = "form-group";

            Label lblQuestion = new Label();
            lblQuestion.Text = "Question Text *";
            lblQuestion.CssClass = "form-label";

            TextBox txtQuestion = new TextBox();
            txtQuestion.ID = $"txtQuestion_{index}";
            txtQuestion.CssClass = "form-control";
            txtQuestion.TextMode = TextBoxMode.MultiLine;
            txtQuestion.Rows = 2;
            txtQuestion.Text = question.QuestionText;
            txtQuestion.Attributes.Add("placeholder", "Enter your question here...");

            // Disable question editing if quiz has been attempted
            if (isQuizAttempted)
            {
                txtQuestion.Enabled = false;
            }

            questionTextPanel.Controls.Add(lblQuestion);
            questionTextPanel.Controls.Add(txtQuestion);

            // Options
            Panel optionsPanel = new Panel();
            optionsPanel.CssClass = "options-grid";

            // Option A
            Panel optionAPanel = new Panel();
            optionAPanel.CssClass = "option-group";
            Label lblA = new Label();
            lblA.Text = "A";
            lblA.CssClass = "option-label";
            TextBox txtOptionA = new TextBox();
            txtOptionA.ID = $"txtOptionA_{index}";
            txtOptionA.CssClass = "form-control";
            txtOptionA.Text = question.OptionA;
            txtOptionA.Attributes.Add("placeholder", "Option A");
            if (isQuizAttempted) txtOptionA.Enabled = false;
            optionAPanel.Controls.Add(lblA);
            optionAPanel.Controls.Add(txtOptionA);

            // Option B
            Panel optionBPanel = new Panel();
            optionBPanel.CssClass = "option-group";
            Label lblB = new Label();
            lblB.Text = "B";
            lblB.CssClass = "option-label";
            TextBox txtOptionB = new TextBox();
            txtOptionB.ID = $"txtOptionB_{index}";
            txtOptionB.CssClass = "form-control";
            txtOptionB.Text = question.OptionB;
            txtOptionB.Attributes.Add("placeholder", "Option B");
            if (isQuizAttempted) txtOptionB.Enabled = false;
            optionBPanel.Controls.Add(lblB);
            optionBPanel.Controls.Add(txtOptionB);

            // Option C
            Panel optionCPanel = new Panel();
            optionCPanel.CssClass = "option-group";
            Label lblC = new Label();
            lblC.Text = "C";
            lblC.CssClass = "option-label";
            TextBox txtOptionC = new TextBox();
            txtOptionC.ID = $"txtOptionC_{index}";
            txtOptionC.CssClass = "form-control";
            txtOptionC.Text = question.OptionC;
            txtOptionC.Attributes.Add("placeholder", "Option C");
            if (isQuizAttempted) txtOptionC.Enabled = false;
            optionCPanel.Controls.Add(lblC);
            optionCPanel.Controls.Add(txtOptionC);

            // Option D
            Panel optionDPanel = new Panel();
            optionDPanel.CssClass = "option-group";
            Label lblD = new Label();
            lblD.Text = "D";
            lblD.CssClass = "option-label";
            TextBox txtOptionD = new TextBox();
            txtOptionD.ID = $"txtOptionD_{index}";
            txtOptionD.CssClass = "form-control";
            txtOptionD.Text = question.OptionD;
            txtOptionD.Attributes.Add("placeholder", "Option D");
            if (isQuizAttempted) txtOptionD.Enabled = false;
            optionDPanel.Controls.Add(lblD);
            optionDPanel.Controls.Add(txtOptionD);

            optionsPanel.Controls.Add(optionAPanel);
            optionsPanel.Controls.Add(optionBPanel);
            optionsPanel.Controls.Add(optionCPanel);
            optionsPanel.Controls.Add(optionDPanel);

            // Correct answer section
            Panel correctPanel = new Panel();
            correctPanel.CssClass = "correct-answer-section";

            Label lblCorrect = new Label();
            lblCorrect.Text = "Correct Answer *";
            lblCorrect.CssClass = "form-label";

            DropDownList ddlCorrect = new DropDownList();
            ddlCorrect.ID = $"ddlCorrect_{index}";
            ddlCorrect.CssClass = "form-control";
            ddlCorrect.Items.Add(new ListItem("Option A", "A"));
            ddlCorrect.Items.Add(new ListItem("Option B", "B"));
            ddlCorrect.Items.Add(new ListItem("Option C", "C"));
            ddlCorrect.Items.Add(new ListItem("Option D", "D"));
            ddlCorrect.SelectedValue = question.CorrectAnswer;

            // Disable correct answer selection if quiz has been attempted
            if (isQuizAttempted)
            {
                ddlCorrect.Enabled = false;
            }

            correctPanel.Controls.Add(lblCorrect);
            correctPanel.Controls.Add(ddlCorrect);

            // Assemble the question panel
            questionPanel.Controls.Add(hfQuestionId);
            questionPanel.Controls.Add(headerPanel);
            questionPanel.Controls.Add(questionTextPanel);
            questionPanel.Controls.Add(optionsPanel);
            questionPanel.Controls.Add(correctPanel);

            phQuestions.Controls.Add(questionPanel);
        }

        private Control FindControlByID(string id)
        {
            return FindControlRecursive(phQuestions, id);
        }

        private Control FindControlRecursive(Control parent, string id)
        {
            if (parent.ID == id) return parent;

            foreach (Control child in parent.Controls)
            {
                Control found = FindControlRecursive(child, id);
                if (found != null) return found;
            }

            return null;
        }

        private void UpdateEmptyState()
        {
            emptyState.Visible = QuestionCount == 0;
        }

        // Helper method to check if quiz has been attempted
        private bool IsQuizAttempted()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string checkQuizAttemptsSql = "SELECT COUNT(*) FROM QuizAttempt WHERE QuizID = @QuizID";
                    SqlCommand checkQuizAttemptsCmd = new SqlCommand(checkQuizAttemptsSql, conn);
                    checkQuizAttemptsCmd.Parameters.AddWithValue("@QuizID", quizId);

                    conn.Open();
                    int totalAttempts = (int)checkQuizAttemptsCmd.ExecuteScalar();

                    return totalAttempts > 0;
                }
            }
            catch
            {
                // If there's an error checking, assume it's attempted for safety
                return true;
            }
        }

        // Helper method to disable form controls when quiz has been attempted
        private void DisableFormControls()
        {
            try
            {
                // Disable quiz information controls
                if (txtQuizTitle != null) txtQuizTitle.Enabled = false;
                if (txtQuizDescription != null) txtQuizDescription.Enabled = false;
                if (txtPassingScore != null) txtPassingScore.Enabled = false;
                if (ddlCourses != null) ddlCourses.Enabled = false;

                // Find and disable the Add Question button
                if (Page.FindControl("btnAddQuestion") is Button btnAdd)
                {
                    btnAdd.Enabled = false;
                    btnAdd.CssClass += " disabled";
                }

                // Find and disable the Update Quiz button
                if (Page.FindControl("btnUpdateQuiz") is Button btnUpdate)
                {
                    btnUpdate.Enabled = false;
                    btnUpdate.CssClass += " disabled";
                }
            }
            catch
            {
                // Ignore errors in disabling controls
            }
        }

        // FIXED: Correct method signature for button click event
        protected void btnUpdateQuiz_Click(object sender, EventArgs e)
        {
            try
            {
                // Save current form data first
                SaveCurrentQuestionsFromForm();

                // Get questions from ViewState
                var questions = Questions;

                // Validate
                if (!ValidateQuiz(questions))
                    return;

                // Update in database
                UpdateQuizInDatabase(questions);

                ShowSuccess("Quiz updated successfully!");
            }
            catch (Exception ex)
            {
                ShowError("Error updating quiz: " + ex.Message);
            }
        }

        private bool ValidateQuiz(List<Question> questions)
        {
            // Check course selection
            if (ddlCourses.SelectedValue == "0")
            {
                ShowError("Please select a course.");
                return false;
            }

            // Check quiz title
            if (string.IsNullOrWhiteSpace(txtQuizTitle.Text))
            {
                ShowError("Please enter a quiz title.");
                return false;
            }

            // Check passing score
            if (!int.TryParse(txtPassingScore.Text, out int passingScore) || passingScore < 0 || passingScore > 100)
            {
                ShowError("Please enter a valid passing score between 0 and 100.");
                return false;
            }

            // Check questions
            if (questions.Count == 0)
            {
                ShowError("Please add at least one question.");
                return false;
            }

            // Validate each question
            for (int i = 0; i < questions.Count; i++)
            {
                var q = questions[i];

                if (string.IsNullOrWhiteSpace(q.QuestionText))
                {
                    ShowError($"Please enter text for Question {i + 1}.");
                    return false;
                }

                if (string.IsNullOrWhiteSpace(q.OptionA) || string.IsNullOrWhiteSpace(q.OptionB) ||
                    string.IsNullOrWhiteSpace(q.OptionC) || string.IsNullOrWhiteSpace(q.OptionD))
                {
                    ShowError($"Please fill in all options for Question {i + 1}.");
                    return false;
                }
            }

            return true;
        }

        private void UpdateQuizInDatabase(List<Question> questions)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                SqlTransaction transaction = conn.BeginTransaction();

                try
                {
                    // CORRECT: Check if quiz has been attempted by ANY student using QuizAttempt table
                    string checkQuizAttemptsSql = "SELECT COUNT(*) FROM QuizAttempt WHERE QuizID = @QuizID";

                    SqlCommand checkQuizAttemptsCmd = new SqlCommand(checkQuizAttemptsSql, conn, transaction);
                    checkQuizAttemptsCmd.Parameters.AddWithValue("@QuizID", quizId);

                    int totalAttempts = (int)checkQuizAttemptsCmd.ExecuteScalar();

                    if (totalAttempts > 0)
                    {
                        // Quiz has been attempted - CANNOT be customized at all
                        transaction.Rollback();
                        ShowError($"Cannot update quiz. Quiz has been attempted by {totalAttempts} student(s).");
                        return;
                    }

                    // Quiz has NOT been attempted - Safe to update everything

                    // Update quiz basic information
                    string updateQuizSql = @"
                        UPDATE QuizStudents 
                        SET CourseID = @CourseID, Title = @Title, Description = @Description, 
                            PassingScore = @PassingScore
                        WHERE QuizID = @QuizID";

                    SqlCommand quizCmd = new SqlCommand(updateQuizSql, conn, transaction);
                    quizCmd.Parameters.AddWithValue("@QuizID", quizId);
                    quizCmd.Parameters.AddWithValue("@CourseID", Convert.ToInt32(ddlCourses.SelectedValue));
                    quizCmd.Parameters.AddWithValue("@Title", txtQuizTitle.Text.Trim());
                    quizCmd.Parameters.AddWithValue("@Description", txtQuizDescription.Text.Trim());
                    quizCmd.Parameters.AddWithValue("@PassingScore", Convert.ToInt32(txtPassingScore.Text));

                    quizCmd.ExecuteNonQuery();

                    // Get existing question IDs
                    string getExistingQuestionsSql = "SELECT QuestionID FROM QuizQuestion WHERE QuizID = @QuizID";
                    SqlCommand getExistingCmd = new SqlCommand(getExistingQuestionsSql, conn, transaction);
                    getExistingCmd.Parameters.AddWithValue("@QuizID", quizId);

                    var existingQuestionIds = new List<int>();
                    SqlDataReader existingReader = getExistingCmd.ExecuteReader();
                    while (existingReader.Read())
                    {
                        existingQuestionIds.Add(Convert.ToInt32(existingReader["QuestionID"]));
                    }
                    existingReader.Close();

                    // Track which questions are being kept
                    var keptQuestionIds = new List<int>();

                    // Update/Insert questions
                    for (int i = 0; i < questions.Count; i++)
                    {
                        var q = questions[i];

                        if (q.QuestionID > 0) // Existing question
                        {
                            keptQuestionIds.Add(q.QuestionID);

                            string updateQuestionSql = @"
                                UPDATE QuizQuestion 
                                SET QuestionText = @QuestionText, OptionA = @OptionA, OptionB = @OptionB, 
                                    OptionC = @OptionC, OptionD = @OptionD, CorrectAnswer = @CorrectAnswer, 
                                    QuestionOrder = @QuestionOrder
                                WHERE QuestionID = @QuestionID";

                            SqlCommand updateQuestionCmd = new SqlCommand(updateQuestionSql, conn, transaction);
                            updateQuestionCmd.Parameters.AddWithValue("@QuestionID", q.QuestionID);
                            updateQuestionCmd.Parameters.AddWithValue("@QuestionText", q.QuestionText);
                            updateQuestionCmd.Parameters.AddWithValue("@OptionA", q.OptionA);
                            updateQuestionCmd.Parameters.AddWithValue("@OptionB", q.OptionB);
                            updateQuestionCmd.Parameters.AddWithValue("@OptionC", q.OptionC);
                            updateQuestionCmd.Parameters.AddWithValue("@OptionD", q.OptionD);
                            updateQuestionCmd.Parameters.AddWithValue("@CorrectAnswer", q.CorrectAnswer);
                            updateQuestionCmd.Parameters.AddWithValue("@QuestionOrder", i + 1);

                            updateQuestionCmd.ExecuteNonQuery();
                        }
                        else // New question
                        {
                            string insertQuestionSql = @"
                                INSERT INTO QuizQuestion 
                                (QuizID, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectAnswer, QuestionOrder) 
                                VALUES (@QuizID, @QuestionText, @OptionA, @OptionB, @OptionC, @OptionD, @CorrectAnswer, @QuestionOrder)";

                            SqlCommand insertQuestionCmd = new SqlCommand(insertQuestionSql, conn, transaction);
                            insertQuestionCmd.Parameters.AddWithValue("@QuizID", quizId);
                            insertQuestionCmd.Parameters.AddWithValue("@QuestionText", q.QuestionText);
                            insertQuestionCmd.Parameters.AddWithValue("@OptionA", q.OptionA);
                            insertQuestionCmd.Parameters.AddWithValue("@OptionB", q.OptionB);
                            insertQuestionCmd.Parameters.AddWithValue("@OptionC", q.OptionC);
                            insertQuestionCmd.Parameters.AddWithValue("@OptionD", q.OptionD);
                            insertQuestionCmd.Parameters.AddWithValue("@CorrectAnswer", q.CorrectAnswer);
                            insertQuestionCmd.Parameters.AddWithValue("@QuestionOrder", i + 1);

                            insertQuestionCmd.ExecuteNonQuery();
                        }
                    }

                    // Delete questions that were removed (safe since no attempts exist)
                    var questionsToDelete = existingQuestionIds.Except(keptQuestionIds).ToList();
                    foreach (int questionIdToDelete in questionsToDelete)
                    {
                        string deleteQuestionSql = "DELETE FROM QuizQuestion WHERE QuestionID = @QuestionID";
                        SqlCommand deleteQuestionCmd = new SqlCommand(deleteQuestionSql, conn, transaction);
                        deleteQuestionCmd.Parameters.AddWithValue("@QuestionID", questionIdToDelete);
                        deleteQuestionCmd.ExecuteNonQuery();
                    }

                    transaction.Commit();
                }
                catch
                {
                    transaction.Rollback();
                    throw;
                }
            }
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            // Reload the original data
            LoadQuizData();
            HideMessages();
        }

        protected void btnBack_Click(object sender, EventArgs e)
        {
            Response.Redirect("Lecture - ManageQuizzes.aspx");
        }

        private void ShowSuccess(string message)
        {
            pnlSuccess.Visible = true;
            pnlError.Visible = false;
            pnlWarning.Visible = false;
            lblSuccess.Text = message;
        }

        private void ShowError(string message)
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = true;
            pnlWarning.Visible = false;
            lblError.Text = message;
        }

        private void ShowWarning(string message)
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = false;
            pnlWarning.Visible = true;
            lblWarning.Text = message;
        }

        private void HideMessages()
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = false;
            pnlWarning.Visible = false;
        }
    }
}