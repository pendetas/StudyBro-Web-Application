using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;

namespace Lecture_Student__Update_
{
    public partial class Student___QuizBadge : System.Web.UI.Page
    {
        string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["username"] == null)
            {
                Response.Redirect("Student - Login.aspx", false);
                return;
            }

            if (!IsPostBack)
            {
                // Load user data (username only and profile picture)
                LoadUserData();
                ValidateAndCreateQuizBadges();
                LoadQuizBadges();
                LoadStats();
            }
        }

        private void LoadUserData()
        {
            string username = Session["username"].ToString();

            // Set username in sidebar immediately - no database reading for name
            lblUserName.Text = username;
            System.Diagnostics.Debug.WriteLine("Showing username in sidebar: " + username);

            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();

                    // Only get UserId and ProfilePicture - don't read any name fields
                    string query = "SELECT UserId, ProfilePicture FROM UserTable WHERE username = @username";
                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@username", username);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // Get student ID for quiz functionality
                                Session["studentId"] = reader["UserId"].ToString();
                                System.Diagnostics.Debug.WriteLine("Student ID found: " + reader["UserId"].ToString());

                                // Handle profile picture
                                string profilePicture = "";
                                if (reader["ProfilePicture"] != DBNull.Value)
                                {
                                    profilePicture = reader["ProfilePicture"].ToString();
                                }

                                SetProfilePicture(profilePicture);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading user data: " + ex.Message, true);
                System.Diagnostics.Debug.WriteLine("Error loading profile data: " + ex.Message);
                // Username is already set above, so no need to set it again
            }
        }

        /// <summary>
        /// Sets the profile picture or shows default icon
        /// </summary>
        /// <param name="profilePicturePath">Path to profile picture or empty/null for default</param>
        private void SetProfilePicture(string profilePicturePath)
        {
            try
            {
                // Check if user has a valid profile picture
                bool hasProfilePicture = !string.IsNullOrEmpty(profilePicturePath) &&
                                        !profilePicturePath.Contains("placeholder") &&
                                        profilePicturePath.Trim() != "" &&
                                        !profilePicturePath.Contains("via.placeholder.com");

                if (hasProfilePicture)
                {
                    // User has a profile picture - show image, hide default icon
                    imgProfilePic.ImageUrl = profilePicturePath;
                    imgProfilePic.Visible = true;

                    // Add CSS class to profile container to hide default icon
                    profileImageContainer.Attributes["class"] = "profile-image has-image";

                    System.Diagnostics.Debug.WriteLine("Profile picture set: " + profilePicturePath);
                }
                else
                {
                    // No profile picture - show default icon, hide image
                    imgProfilePic.Visible = false;
                    imgProfilePic.ImageUrl = ""; // Clear any existing URL

                    // Remove has-image class to show default icon
                    profileImageContainer.Attributes["class"] = "profile-image";

                    System.Diagnostics.Debug.WriteLine("Using default profile icon");
                }
            }
            catch (Exception ex)
            {
                // If there's any error, fall back to default icon
                imgProfilePic.Visible = false;
                imgProfilePic.ImageUrl = "";
                profileImageContainer.Attributes["class"] = "profile-image";

                System.Diagnostics.Debug.WriteLine("Error setting profile picture, using default: " + ex.Message);
            }
        }

        private void ValidateAndCreateQuizBadges()
        {
            try
            {
                int studentId = GetStudentId();
                if (studentId == 0) return;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Find passed quizzes without badges
                    string checkPassedQuizzesSql = @"
                        SELECT DISTINCT qa.QuizID, c.CourseID, c.Title as CourseTitle, 
                               c.InstructorName, qs.Title as QuizTitle, qa.Score, qs.PassingScore
                        FROM QuizAttempt qa
                        INNER JOIN QuizStudents qs ON qa.QuizID = qs.QuizID
                        INNER JOIN Courses c ON qs.CourseID = c.CourseID
                        WHERE qa.StudentID = @StudentID AND qa.IsPassed = 1
                        AND NOT EXISTS (SELECT 1 FROM QuizBadge qb WHERE qb.StudentID = qa.StudentID AND qb.QuizID = qa.QuizID)";

                    SqlCommand checkCmd = new SqlCommand(checkPassedQuizzesSql, conn);
                    checkCmd.Parameters.AddWithValue("@StudentID", studentId);
                    SqlDataReader reader = checkCmd.ExecuteReader();

                    var passedQuizzes = new System.Collections.Generic.List<dynamic>();
                    while (reader.Read())
                    {
                        passedQuizzes.Add(new
                        {
                            QuizID = Convert.ToInt32(reader["QuizID"]),
                            CourseID = Convert.ToInt32(reader["CourseID"]),
                            CourseTitle = reader["CourseTitle"].ToString(),
                            QuizTitle = reader["QuizTitle"].ToString(),
                            Score = Convert.ToInt32(reader["Score"])
                        });
                    }
                    reader.Close();

                    int badgesCreated = 0;
                    foreach (var quiz in passedQuizzes)
                    {
                        string badgeName = $"{quiz.CourseTitle} - Quiz Master";
                        string badgeDescription = $"Successfully passed '{quiz.QuizTitle}' with {quiz.Score}% score!";

                        string insertBadgeSql = @"
                            INSERT INTO QuizBadge (StudentID, QuizID, CourseID, BadgeName, BadgeDescription, Score)
                            VALUES (@StudentID, @QuizID, @CourseID, @BadgeName, @BadgeDescription, @Score)";

                        SqlCommand insertCmd = new SqlCommand(insertBadgeSql, conn);
                        insertCmd.Parameters.AddWithValue("@StudentID", studentId);
                        insertCmd.Parameters.AddWithValue("@QuizID", quiz.QuizID);
                        insertCmd.Parameters.AddWithValue("@CourseID", quiz.CourseID);
                        insertCmd.Parameters.AddWithValue("@BadgeName", badgeName);
                        insertCmd.Parameters.AddWithValue("@BadgeDescription", badgeDescription);
                        insertCmd.Parameters.AddWithValue("@Score", quiz.Score);
                        insertCmd.ExecuteNonQuery();
                        badgesCreated++;
                    }

                    if (badgesCreated > 0)
                    {
                        ShowAlert($"🎉 You earned {badgesCreated} new quiz badge(s)!", "success");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Error: " + ex.Message, "error");
            }
        }

        private void LoadQuizBadges()
        {
            try
            {
                int studentId = GetStudentId();
                if (studentId == 0) return;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = @"
                        SELECT c.CourseID, c.Title as CourseTitle, c.InstructorName,
                               qs.QuizID, qs.Title as QuizTitle, qs.PassingScore,
                               CASE WHEN qa.IsPassed = 1 THEN 'Passed'
                                    WHEN qa.IsPassed = 0 THEN 'Failed'
                                    ELSE 'Not Taken' END as QuizStatus,
                               ISNULL(qa.Score, 0) as Score,
                               qb.BadgeID, qb.BadgeName, qb.IsClaimed
                        FROM CourseEnrollment ce
                        INNER JOIN Courses c ON ce.CourseID = c.CourseID
                        INNER JOIN QuizStudents qs ON c.CourseID = qs.CourseID
                        LEFT JOIN (SELECT DISTINCT StudentID, QuizID, IsPassed, Score
                                   FROM QuizAttempt qa1
                                   WHERE qa1.AttemptDate = (SELECT MAX(AttemptDate) FROM QuizAttempt qa2 
                                                           WHERE qa2.StudentID = qa1.StudentID AND qa2.QuizID = qa1.QuizID)
                                  ) qa ON qs.QuizID = qa.QuizID AND qa.StudentID = ce.StudentID
                        LEFT JOIN QuizBadge qb ON qs.QuizID = qb.QuizID AND qb.StudentID = ce.StudentID
                        WHERE ce.StudentID = @StudentID AND ce.Progress >= 100
                        ORDER BY c.Title";

                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.HasRows)
                    {
                        rptQuizBadges.DataSource = reader;
                        rptQuizBadges.DataBind();
                        pnlNoQuizzes.Visible = false;
                    }
                    else
                    {
                        pnlNoQuizzes.Visible = true;
                        rptQuizBadges.Visible = false;
                    }
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Error: " + ex.Message, "error");
            }
        }

        private void LoadStats()
        {
            try
            {
                int studentId = GetStudentId();
                if (studentId == 0) return;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string totalSql = "SELECT COUNT(DISTINCT qs.QuizID) FROM CourseEnrollment ce INNER JOIN QuizStudents qs ON ce.CourseID = qs.CourseID WHERE ce.StudentID = @StudentID AND ce.Progress >= 100";
                    SqlCommand totalCmd = new SqlCommand(totalSql, conn);
                    totalCmd.Parameters.AddWithValue("@StudentID", studentId);
                    lblTotalQuizzes.Text = totalCmd.ExecuteScalar().ToString();

                    string passedSql = "SELECT COUNT(DISTINCT qa.QuizID) FROM QuizAttempt qa WHERE qa.StudentID = @StudentID AND qa.IsPassed = 1";
                    SqlCommand passedCmd = new SqlCommand(passedSql, conn);
                    passedCmd.Parameters.AddWithValue("@StudentID", studentId);
                    lblPassedQuizzes.Text = passedCmd.ExecuteScalar().ToString();

                    string earnedSql = "SELECT COUNT(*) FROM QuizBadge WHERE StudentID = @StudentID";
                    SqlCommand earnedCmd = new SqlCommand(earnedSql, conn);
                    earnedCmd.Parameters.AddWithValue("@StudentID", studentId);
                    lblEarnedBadges.Text = earnedCmd.ExecuteScalar().ToString();
                }
            }
            catch
            {
                lblTotalQuizzes.Text = "0";
                lblPassedQuizzes.Text = "0";
                lblEarnedBadges.Text = "0";
            }
        }

        protected void rptQuizBadges_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "TakeQuiz")
                {
                    int courseId = Convert.ToInt32(e.CommandArgument);
                    Response.Redirect($"Student-QuizTaking.aspx?courseId={courseId}");
                }
                else if (e.CommandName == "ClaimBadge")
                {
                    int badgeId = Convert.ToInt32(e.CommandArgument);
                    ClaimQuizBadge(badgeId);
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Error: " + ex.Message, "error");
            }
        }

        private void ClaimQuizBadge(int badgeId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "UPDATE QuizBadge SET IsClaimed = 1, ClaimedDate = GETDATE() WHERE BadgeID = @BadgeID AND StudentID = @StudentID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@BadgeID", badgeId);
                    cmd.Parameters.AddWithValue("@StudentID", GetStudentId());

                    conn.Open();
                    int rows = cmd.ExecuteNonQuery();

                    if (rows > 0)
                    {
                        ShowAlert("🏆 Badge claimed successfully!", "success");
                        LoadQuizBadges();
                        LoadStats();
                    }
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Error: " + ex.Message, "error");
            }
        }

        protected string GetQuizStatusClass(object status)
        {
            string statusStr = status?.ToString() ?? "Not Taken";
            switch (statusStr)
            {
                case "Passed": return "passed";
                case "Failed": return "failed";
                default: return "not-taken";
            }
        }

        protected string GetStatusBadgeClass(object status)
        {
            string statusStr = status?.ToString() ?? "Not Taken";
            switch (statusStr)
            {
                case "Passed": return "status-passed";
                case "Failed": return "status-failed";
                default: return "status-pending";
            }
        }

        protected string GetStatusText(object status)
        {
            string statusStr = status?.ToString() ?? "Not Taken";
            switch (statusStr)
            {
                case "Passed": return "✓ PASSED";
                case "Failed": return "✗ FAILED";
                default: return "⏳ PENDING";
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Student - Login.aspx");
        }

        private int GetStudentId()
        {
            try
            {
                if (Session["studentId"] != null)
                    return Convert.ToInt32(Session["studentId"]);

                string username = Session["username"].ToString();
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT UserId FROM UserTable WHERE username = @Username";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@Username", username);

                    conn.Open();
                    object result = cmd.ExecuteScalar();

                    if (result != null)
                    {
                        int studentId = Convert.ToInt32(result);
                        Session["studentId"] = studentId;
                        return studentId;
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error getting student ID: " + ex.Message);
            }
            return 0;
        }

        private void ShowAlert(string message, string type)
        {
            lblAlert.Visible = true;
            lblAlert.Text = message;
            lblAlert.CssClass = "alert alert-" + type;
        }

        // Helper method to show messages
        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Visible = true;
            lblMessage.Text = message;
            lblMessage.CssClass = isError ? "alert-message alert-error" : "alert-message alert-success";
        }
    }
}