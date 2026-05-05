using System;
using System.Web;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;

namespace Student
{
    public partial class Dashboard : System.Web.UI.Page
    {
        // Connection string for database access
        string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["username"] == null)
            {
                Response.Redirect("Student - Login.aspx", false);
                return;
            }

            if (!IsPostBack)
            {
                // Check for login success message - use username instead of fullName
                if (Session["loginSuccess"] != null)
                {
                    string username = Session["username"].ToString();
                    ShowAlert("Login Successful! Welcome back, " + username + "!", "success");
                    Session["loginSuccess"] = null; // Clear the flag
                }

                // Load your existing data
                LoadUserData();
                LoadDashboardStats();
            }
        }

        private void ShowAlert(string message, string type)
        {
            lblAlert.Visible = true;
            lblAlert.Text = message;
            lblAlert.CssClass = "alert-message alert-" + type;
        }

        private void LoadUserData()
        {
            string username = Session["username"].ToString();

            // Set username in sidebar immediately - no database reading for name
            lblUserName.Text = username;
            System.Diagnostics.Debug.WriteLine("Showing username in sidebar: " + username);

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Only get UserId and ProfilePicture - don't read any name fields
                    SqlCommand cmd = new SqlCommand("SELECT UserId, ProfilePicture FROM UserTable WHERE username = @Username", conn);
                    cmd.Parameters.AddWithValue("@Username", username);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        // Get student ID
                        string studentId = reader["UserId"].ToString();
                        Session["studentId"] = studentId;
                        System.Diagnostics.Debug.WriteLine("Student ID found: " + studentId);

                        // Handle profile picture only
                        string profilePicture = "";
                        if (reader["ProfilePicture"] != DBNull.Value)
                        {
                            profilePicture = reader["ProfilePicture"].ToString();
                        }

                        SetProfilePicture(profilePicture);
                    }
                    else
                    {
                        ShowAlert("User not found in database", "error");
                        return;
                    }
                    reader.Close();
                }

                // Call LoadCourseProgress after loading user data
                LoadCourseProgress();

            }
            catch (Exception ex)
            {
                ShowAlert("Error loading user data: " + ex.Message, "error");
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

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            if (Request.Cookies["UserInfo"] != null)
            {
                HttpCookie expiredCookie = new HttpCookie("UserInfo", "");
                expiredCookie.Expires = DateTime.Now.AddDays(-1);
                expiredCookie.Path = Request.Cookies["UserInfo"].Path;
                Response.Cookies.Add(expiredCookie);
            }

            Response.Redirect("Student - Login.aspx");
        }

        private void LoadCourseProgress()
        {
            try
            {
                if (Session["studentId"] == null)
                {
                    ShowAlert("Student ID not found in session", "error");
                    lblNoCourses.Visible = true;
                    lblNoCourses.Text = "Student ID not available. Please login again.";
                    rptCourseProgress.Visible = false;
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    int studentId = Convert.ToInt32(Session["studentId"]);
                    System.Diagnostics.Debug.WriteLine("Looking for courses for student ID: " + studentId);

                    // Check if CourseEnrollment table has any data
                    string checkSql = "SELECT COUNT(*) FROM CourseEnrollment WHERE StudentID = @studentId";
                    SqlCommand checkCmd = new SqlCommand(checkSql, conn);
                    checkCmd.Parameters.AddWithValue("@studentId", studentId);

                    conn.Open();
                    int enrollmentCount = (int)checkCmd.ExecuteScalar();
                    System.Diagnostics.Debug.WriteLine("Enrollment count: " + enrollmentCount);

                    if (enrollmentCount == 0)
                    {
                        lblNoCourses.Visible = true;
                        lblNoCourses.Text = "You haven't enrolled in any courses yet.";
                        rptCourseProgress.Visible = false;
                        return;
                    }

                    // JOIN CourseEnrollment with Courses table
                    string sql = @"SELECT c.Title, c.Description, c.InstructorName,
                          ce.CourseID, ce.EnrollmentDate, ce.Status, 
                          CASE WHEN ce.Progress IS NULL THEN 0 ELSE ce.Progress END as Progress
                          FROM CourseEnrollment ce 
                          INNER JOIN Courses c ON ce.CourseID = c.CourseID
                          WHERE ce.StudentID = @studentId 
                          ORDER BY ce.EnrollmentDate DESC";

                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@studentId", studentId);

                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.HasRows)
                    {
                        rptCourseProgress.DataSource = reader;
                        rptCourseProgress.DataBind();
                        lblNoCourses.Visible = false;
                        rptCourseProgress.Visible = true;
                        System.Diagnostics.Debug.WriteLine("Course progress loaded successfully");
                    }
                    else
                    {
                        lblNoCourses.Visible = true;
                        lblNoCourses.Text = "No course data found after JOIN operation.";
                        rptCourseProgress.Visible = false;
                        System.Diagnostics.Debug.WriteLine("No data returned from JOIN query");
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading course progress: " + ex.Message);
                ShowAlert("Error loading course progress: " + ex.Message, "error");
                lblNoCourses.Visible = true;
                lblNoCourses.Text = "Error loading course data: " + ex.Message;
                rptCourseProgress.Visible = false;
            }
        }

        private int GetEnrolledCoursesCount()
        {
            try
            {
                if (Session["studentId"] == null)
                    return 0;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = @"SELECT COUNT(*) FROM CourseEnrollment 
                          WHERE StudentID = @StudentID";

                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@StudentID", Convert.ToInt32(Session["studentId"]));

                    conn.Open();
                    return (int)cmd.ExecuteScalar();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error getting enrolled courses count: " + ex.Message);
                return 0;
            }
        }

        private int GetCompletedLessonsCount()
        {
            try
            {
                if (Session["studentId"] == null)
                    return 0;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = @"SELECT ISNULL(SUM(Progress / 25), 0) as CompletedLessons
                          FROM CourseEnrollment 
                          WHERE StudentID = @StudentID AND Progress > 0";

                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@StudentID", Convert.ToInt32(Session["studentId"]));

                    conn.Open();
                    object result = cmd.ExecuteScalar();
                    return result != DBNull.Value ? Convert.ToInt32(result) : 0;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error getting completed lessons count: " + ex.Message);
                return 0;
            }
        }

        private void LoadDashboardStats()
        {
            try
            {
                int enrolledCount = GetEnrolledCoursesCount();
                lblEnrolledCourses.Text = enrolledCount.ToString();

                int completedLessons = GetCompletedLessonsCount();
                lblCompletedLessons.Text = completedLessons.ToString();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading dashboard stats: " + ex.Message);
                lblEnrolledCourses.Text = "0";
                lblCompletedLessons.Text = "0";
            }
        }
    }
}