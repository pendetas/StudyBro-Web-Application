using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Lecture_Student__Update_
{
    public partial class Lecture___ManageQuizzes : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
        private int lecturerId;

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

                LoadCourseFilter();
                LoadQuizzes();
                LoadStats();
            }
            else
            {
                lecturerId = GetLecturerIdFromSession();

                // Handle stats refresh
                if (Request.Form[hfRefreshStats.UniqueID] == "loaded")
                {
                    LoadStats();
                }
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

        private void LoadCourseFilter()
        {
            try
            {
                ddlCourseFilter.Items.Clear();
                ddlCourseFilter.Items.Add(new ListItem("All Courses", "0"));

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT CourseID, Title FROM Courses WHERE LecturerID = @lecturerId ORDER BY Title";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@lecturerId", lecturerId);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    while (reader.Read())
                    {
                        ddlCourseFilter.Items.Add(new ListItem(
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

        private void LoadQuizzes()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // FIXED: Now correctly counts attempts from QuizAttempt table
                    string sql = @"
                        SELECT 
                            q.QuizID,
                            q.Title,
                            q.Description,
                            q.PassingScore,
                            c.Title as CourseTitle,
                            c.CourseID,
                            (SELECT COUNT(*) FROM QuizQuestion qq WHERE qq.QuizID = q.QuizID) as QuestionCount,
                            ISNULL((SELECT COUNT(*) FROM QuizAttempt qa WHERE qa.QuizID = q.QuizID), 0) as AttemptCount
                        FROM QuizStudents q
                        INNER JOIN Courses c ON q.CourseID = c.CourseID
                        WHERE c.LecturerID = @lecturerId";

                    // Add course filter
                    if (ddlCourseFilter.SelectedValue != "0")
                    {
                        sql += " AND c.CourseID = @courseId";
                    }

                    // Add search filter
                    if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                    {
                        sql += " AND (q.Title LIKE @search OR q.Description LIKE @search OR c.Title LIKE @search)";
                    }

                    sql += " ORDER BY q.QuizID DESC";

                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@lecturerId", lecturerId);

                    if (ddlCourseFilter.SelectedValue != "0")
                    {
                        cmd.Parameters.AddWithValue("@courseId", ddlCourseFilter.SelectedValue);
                    }

                    if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                    {
                        cmd.Parameters.AddWithValue("@search", "%" + txtSearch.Text.Trim() + "%");
                    }

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    DataTable dt = new DataTable();
                    dt.Load(reader);

                    // Add a default CreatedDate column if it doesn't exist
                    if (!dt.Columns.Contains("CreatedDate"))
                    {
                        dt.Columns.Add("CreatedDate", typeof(DateTime));
                        foreach (DataRow row in dt.Rows)
                        {
                            row["CreatedDate"] = DateTime.Now; // Default to current date
                        }
                    }

                    if (dt.Rows.Count > 0)
                    {
                        rptQuizzes.DataSource = dt;
                        rptQuizzes.DataBind();
                        pnlEmptyState.Visible = false;
                    }
                    else
                    {
                        rptQuizzes.DataSource = null;
                        rptQuizzes.DataBind();
                        pnlEmptyState.Visible = true;
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading quizzes: " + ex.Message);
            }
        }

        private void LoadStats()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = @"
                        SELECT 
                            COUNT(DISTINCT q.QuizID) as TotalQuizzes,
                            ISNULL(SUM(qq.QuestionCount), 0) as TotalQuestions,
                            ISNULL(AVG(CAST(q.PassingScore as FLOAT)), 0) as AvgPassingScore
                        FROM QuizStudents q
                        INNER JOIN Courses c ON q.CourseID = c.CourseID
                        LEFT JOIN (
                            SELECT QuizID, COUNT(*) as QuestionCount 
                            FROM QuizQuestion 
                            GROUP BY QuizID
                        ) qq ON q.QuizID = qq.QuizID
                        WHERE c.LecturerID = @lecturerId";

                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@lecturerId", lecturerId);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        lblTotalQuizzes.Text = reader["TotalQuizzes"].ToString();
                        lblTotalQuestions.Text = reader["TotalQuestions"].ToString();

                        double avgScore = Convert.ToDouble(reader["AvgPassingScore"]);
                        lblAvgPassingScore.Text = avgScore.ToString("F0");
                    }
                }
            }
            catch (Exception ex)
            {
                // Don't show error for stats, just set default values
                lblTotalQuizzes.Text = "0";
                lblTotalQuestions.Text = "0";
                lblAvgPassingScore.Text = "0";
            }
        }

        protected void ddlCourseFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadQuizzes();
            HideMessages();
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadQuizzes();
            HideMessages();
        }

        protected void btnBackToCreate_Click(object sender, EventArgs e)
        {
            Response.Redirect("Lecture - CreateQuiz.aspx");
        }

        protected void rptQuizzes_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            try
            {
                int quizId = Convert.ToInt32(e.CommandArgument);

                if (e.CommandName == "Edit")
                {
                    // Redirect to edit page
                    Response.Redirect($"Lecture - EditQuiz.aspx?id={quizId}");
                }
                else if (e.CommandName == "Delete")
                {
                    // Check if quiz has been attempted before allowing deletion
                    if (IsQuizAttempted(quizId))
                    {
                        ShowError("Cannot delete quiz. Quiz has been attempted by students.");
                        return;
                    }

                    // Delete the quiz
                    DeleteQuiz(quizId);
                }
            }
            catch (Exception ex)
            {
                ShowError("Error processing request: " + ex.Message);
            }
        }

        // Helper method to check if quiz has been attempted
        private bool IsQuizAttempted(int quizId)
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

        private void DeleteQuiz(int quizId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    SqlTransaction transaction = conn.BeginTransaction();

                    try
                    {
                        // Verify ownership
                        string verifySql = @"
                            SELECT COUNT(*) 
                            FROM QuizStudents q 
                            INNER JOIN Courses c ON q.CourseID = c.CourseID 
                            WHERE q.QuizID = @quizId AND c.LecturerID = @lecturerId";

                        SqlCommand verifyCmd = new SqlCommand(verifySql, conn, transaction);
                        verifyCmd.Parameters.AddWithValue("@quizId", quizId);
                        verifyCmd.Parameters.AddWithValue("@lecturerId", lecturerId);

                        int count = (int)verifyCmd.ExecuteScalar();
                        if (count == 0)
                        {
                            ShowError("Quiz not found or you don't have permission to delete it.");
                            return;
                        }

                        // Based on your database schema, delete in the correct order:
                        // 1. QuizAnswer (references QuestionID and AttemptID)
                        // 2. QuizAttempt (references QuizID) 
                        // 3. QuizQuestion (references QuizID)
                        // 4. QuizStudents (main quiz table)

                        // Step 1: Delete QuizAnswer records for this quiz
                        string deleteAnswersSql = @"
                            DELETE FROM QuizAnswer 
                            WHERE QuestionID IN (
                                SELECT QuestionID FROM QuizQuestion WHERE QuizID = @quizId
                            )";
                        SqlCommand deleteAnswersCmd = new SqlCommand(deleteAnswersSql, conn, transaction);
                        deleteAnswersCmd.Parameters.AddWithValue("@quizId", quizId);
                        deleteAnswersCmd.ExecuteNonQuery();

                        // Step 2: Delete QuizAttempt records for this quiz
                        string deleteAttemptsSql = "DELETE FROM QuizAttempt WHERE QuizID = @quizId";
                        SqlCommand deleteAttemptsCmd = new SqlCommand(deleteAttemptsSql, conn, transaction);
                        deleteAttemptsCmd.Parameters.AddWithValue("@quizId", quizId);
                        deleteAttemptsCmd.ExecuteNonQuery();

                        // Step 3: Delete QuizQuestion records for this quiz
                        string deleteQuestionsSql = "DELETE FROM QuizQuestion WHERE QuizID = @quizId";
                        SqlCommand deleteQuestionsCmd = new SqlCommand(deleteQuestionsSql, conn, transaction);
                        deleteQuestionsCmd.Parameters.AddWithValue("@quizId", quizId);
                        deleteQuestionsCmd.ExecuteNonQuery();

                        // Step 4: Delete the quiz itself
                        string deleteQuizSql = "DELETE FROM QuizStudents WHERE QuizID = @quizId";
                        SqlCommand deleteQuizCmd = new SqlCommand(deleteQuizSql, conn, transaction);
                        deleteQuizCmd.Parameters.AddWithValue("@quizId", quizId);
                        deleteQuizCmd.ExecuteNonQuery();

                        transaction.Commit();

                        ShowSuccess("Quiz deleted successfully!");
                        LoadQuizzes();
                        LoadStats();
                    }
                    catch (Exception ex)
                    {
                        transaction.Rollback();
                        ShowError("Error deleting quiz: " + ex.Message);
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error deleting quiz: " + ex.Message);
            }
        }

        private void ShowSuccess(string message)
        {
            pnlSuccess.Visible = true;
            pnlError.Visible = false;
            pnlInfo.Visible = false;
            lblSuccess.Text = message;
        }

        private void ShowError(string message)
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = true;
            pnlInfo.Visible = false;
            lblError.Text = message;
        }

      

        private void HideMessages()
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = false;
            pnlInfo.Visible = false;
        }
    }
}