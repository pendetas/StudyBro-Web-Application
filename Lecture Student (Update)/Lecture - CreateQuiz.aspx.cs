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
    public partial class Lecture___CreateQuiz : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
        private int lecturerId;

        // Simple class to hold question data - marked as Serializable for ViewState
        [Serializable]
        public class Question
        {
            public string QuestionText { get; set; } = "";
            public string OptionA { get; set; } = "";
            public string OptionB { get; set; } = "";
            public string OptionC { get; set; } = "";
            public string OptionD { get; set; } = "";
            public string CorrectAnswer { get; set; } = "A";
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

                LoadCourses();
                Questions = new List<Question>(); // Initialize empty questions list
                UpdateEmptyState();
            }
            else
            {
                lecturerId = GetLecturerIdFromSession();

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
                    TextBox txtQuestion = FindControlByID($"txtQuestion_{i}") as TextBox;
                    TextBox txtOptionA = FindControlByID($"txtOptionA_{i}") as TextBox;
                    TextBox txtOptionB = FindControlByID($"txtOptionB_{i}") as TextBox;
                    TextBox txtOptionC = FindControlByID($"txtOptionC_{i}") as TextBox;
                    TextBox txtOptionD = FindControlByID($"txtOptionD_{i}") as TextBox;
                    DropDownList ddlCorrect = FindControlByID($"ddlCorrect_{i}") as DropDownList;

                    if (txtQuestion != null) questions[i].QuestionText = txtQuestion.Text.Trim();
                    if (txtOptionA != null) questions[i].OptionA = txtOptionA.Text.Trim();
                    if (txtOptionB != null) questions[i].OptionB = txtOptionB.Text.Trim();
                    if (txtOptionC != null) questions[i].OptionC = txtOptionC.Text.Trim();
                    if (txtOptionD != null) questions[i].OptionD = txtOptionD.Text.Trim();
                    if (ddlCorrect != null) questions[i].CorrectAnswer = ddlCorrect.SelectedValue;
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

        protected void btnAddQuestion_Click(object sender, EventArgs e)
        {
            try
            {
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
            // Main container
            Panel questionPanel = new Panel();
            questionPanel.CssClass = "question-item";

            // Header with question number and remove button
            Panel headerPanel = new Panel();
            headerPanel.CssClass = "question-header";

            Label lblNumber = new Label();
            lblNumber.Text = $"Question {index + 1}";
            lblNumber.CssClass = "question-number";

            Button btnRemove = new Button();
            btnRemove.Text = "Remove";
            btnRemove.CssClass = "btn-remove";
            btnRemove.CommandArgument = index.ToString();
            btnRemove.Click += btnRemoveQuestion_Click;
            btnRemove.OnClientClick = $"return confirmDelete({index + 1});";

            headerPanel.Controls.Add(lblNumber);
            headerPanel.Controls.Add(btnRemove);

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

            correctPanel.Controls.Add(lblCorrect);
            correctPanel.Controls.Add(ddlCorrect);

            // Assemble the question panel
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

        protected void btnSaveQuiz_Click(object sender, EventArgs e)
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

                // Save to database
                SaveQuizToDatabase(questions);

                ShowSuccess("Quiz created successfully!");
                ClearForm();
            }
            catch (Exception ex)
            {
                ShowError("Error saving quiz: " + ex.Message);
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

        private void SaveQuizToDatabase(List<Question> questions)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                SqlTransaction transaction = conn.BeginTransaction();

                try
                {
                    // Insert quiz
                    string insertQuizSql = @"
                        INSERT INTO QuizStudents (CourseID, Title, Description, PassingScore) 
                        VALUES (@CourseID, @Title, @Description, @PassingScore);
                        SELECT SCOPE_IDENTITY();";

                    SqlCommand quizCmd = new SqlCommand(insertQuizSql, conn, transaction);
                    quizCmd.Parameters.AddWithValue("@CourseID", Convert.ToInt32(ddlCourses.SelectedValue));
                    quizCmd.Parameters.AddWithValue("@Title", txtQuizTitle.Text.Trim());
                    quizCmd.Parameters.AddWithValue("@Description", txtQuizDescription.Text.Trim());
                    quizCmd.Parameters.AddWithValue("@PassingScore", Convert.ToInt32(txtPassingScore.Text));

                    int quizId = Convert.ToInt32(quizCmd.ExecuteScalar());

                    // Insert questions
                    string insertQuestionSql = @"
                        INSERT INTO QuizQuestion 
                        (QuizID, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectAnswer, QuestionOrder) 
                        VALUES (@QuizID, @QuestionText, @OptionA, @OptionB, @OptionC, @OptionD, @CorrectAnswer, @QuestionOrder)";

                    for (int i = 0; i < questions.Count; i++)
                    {
                        var q = questions[i];
                        SqlCommand questionCmd = new SqlCommand(insertQuestionSql, conn, transaction);
                        questionCmd.Parameters.AddWithValue("@QuizID", quizId);
                        questionCmd.Parameters.AddWithValue("@QuestionText", q.QuestionText);
                        questionCmd.Parameters.AddWithValue("@OptionA", q.OptionA);
                        questionCmd.Parameters.AddWithValue("@OptionB", q.OptionB);
                        questionCmd.Parameters.AddWithValue("@OptionC", q.OptionC);
                        questionCmd.Parameters.AddWithValue("@OptionD", q.OptionD);
                        questionCmd.Parameters.AddWithValue("@CorrectAnswer", q.CorrectAnswer);
                        questionCmd.Parameters.AddWithValue("@QuestionOrder", i + 1);

                        questionCmd.ExecuteNonQuery();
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
            Response.Redirect("Lecture - Dashboard.aspx");
        }

        private void ClearForm()
        {
            ddlCourses.SelectedIndex = 0;
            txtQuizTitle.Text = "";
            txtQuizDescription.Text = "";
            txtPassingScore.Text = "70";
            Questions = new List<Question>(); // Clear ViewState questions
            phQuestions.Controls.Clear();
            UpdateEmptyState();
        }

        private void ShowSuccess(string message)
        {
            pnlSuccess.Visible = true;
            pnlError.Visible = false;
            lblSuccess.Text = message;
        }

        private void ShowError(string message)
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = true;
            lblError.Text = message;
        }

        private void HideMessages()
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = false;
        }
    }
}