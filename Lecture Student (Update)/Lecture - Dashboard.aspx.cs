using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Lecture___Students
{
    public partial class Lecture___Dashboard : System.Web.UI.Page
    {
        // Connection string for database access
        string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["username"] == null)
            {
                Response.Redirect("Lecture - Login.aspx", false);
                return;
            }

            if (!IsPostBack)
            {
                // Check for login success message FIRST
                if (Session["loginSuccess"] != null)
                {
                    string fullName = Session["fullName"].ToString();
                    ShowAlert("Login Successful! Welcome back, " + fullName + "!", "success");
                    Session["loginSuccess"] = null; // Clear the flag
                }

                // Load your existing data
                LoadUserData();
                LoadLecturerDashboardStats();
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
                    // Only get essential data - UserId, ProfilePicture, and form data
                    SqlCommand cmd = new SqlCommand("SELECT UserId, FullName, Email, UserType, DateOfBirth, ProfilePicture FROM UserTable WHERE username = @Username", conn);
                    cmd.Parameters.AddWithValue("@Username", username);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        // Store lecturer ID for other operations
                        Session["lecturerId"] = reader["UserId"].ToString();
                        System.Diagnostics.Debug.WriteLine("Lecturer ID found: " + reader["UserId"].ToString());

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
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading profile data: " + ex.Message);
                // Username is already set above, so no need to set it again
                // Set default profile picture in case of error
                SetProfilePicture("");
            }
        }

        /// <summary>
        /// Sets the profile picture or shows default icon for sidebar profile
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
                    sidebarProfileImageContainer.Attributes["class"] = "profile-image has-image";

                    System.Diagnostics.Debug.WriteLine("Profile picture set: " + profilePicturePath);
                }
                else
                {
                    // No profile picture - show default icon, hide image
                    imgProfilePic.Visible = false;
                    imgProfilePic.ImageUrl = "";
                    sidebarProfileImageContainer.Attributes["class"] = "profile-image";

                    System.Diagnostics.Debug.WriteLine("Using default profile icon");
                }
            }
            catch (Exception ex)
            {
                // If there's any error, fall back to default icon
                imgProfilePic.Visible = false;
                imgProfilePic.ImageUrl = "";
                sidebarProfileImageContainer.Attributes["class"] = "profile-image";

                System.Diagnostics.Debug.WriteLine("Error setting profile picture, using default: " + ex.Message);
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            // Clear all session variables
            Session.Clear();
            Session.Abandon();

            // Clear authentication cookie
            if (Request.Cookies["UserInfo"] != null)
            {
                HttpCookie expiredCookie = new HttpCookie("UserInfo", "");
                expiredCookie.Expires = DateTime.Now.AddDays(-1);
                expiredCookie.Path = Request.Cookies["UserInfo"].Path; // Preserve path
                Response.Cookies.Add(expiredCookie);
            }

            // Redirect to login page
            Response.Redirect("Lecture - Login.aspx");
        }

        private int GetManagedCourseCount()
        {
            try
            {
                string username = Session["username"].ToString();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First get the lecturer ID from username
                    string getLecturerIdSql = "SELECT UserId FROM UserTable WHERE username = @username";
                    SqlCommand getIdCmd = new SqlCommand(getLecturerIdSql, conn);
                    getIdCmd.Parameters.AddWithValue("@username", username);

                    conn.Open();
                    object lecturerIdObj = getIdCmd.ExecuteScalar();

                    if (lecturerIdObj != null)
                    {
                        int lecturerId = Convert.ToInt32(lecturerIdObj);

                        string sql = "SELECT COUNT(*) FROM Courses WHERE LecturerID = @LecturerID";
                        SqlCommand cmd = new SqlCommand(sql, conn);
                        cmd.Parameters.AddWithValue("@LecturerID", lecturerId);

                        return (int)cmd.ExecuteScalar();
                    }

                    return 0;
                }
            }
            catch
            {
                return 0;
            }
        }

        private int GetTotalStudentsTaught()
        {
            try
            {
                string username = Session["username"].ToString();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First get the lecturer ID from username
                    string getLecturerIdSql = "SELECT UserId FROM UserTable WHERE username = @username";
                    SqlCommand getIdCmd = new SqlCommand(getLecturerIdSql, conn);
                    getIdCmd.Parameters.AddWithValue("@username", username);

                    conn.Open();
                    object lecturerIdObj = getIdCmd.ExecuteScalar();

                    if (lecturerIdObj != null)
                    {
                        int lecturerId = Convert.ToInt32(lecturerIdObj);

                        string sql = @"
                        SELECT COUNT(DISTINCT ce.StudentID) 
                        FROM CourseEnrollment ce
                        INNER JOIN Courses c ON ce.CourseID = c.CourseID
                        WHERE c.LecturerID = @LecturerID";

                        SqlCommand cmd = new SqlCommand(sql, conn);
                        cmd.Parameters.AddWithValue("@LecturerID", lecturerId);

                        object result = cmd.ExecuteScalar();
                        return result != DBNull.Value ? Convert.ToInt32(result) : 0;
                    }

                    return 0;
                }
            }
            catch
            {
                return 0;
            }
        }

        private void LoadLecturerDashboardStats()
        {
            try
            {
                int courseCount = GetManagedCourseCount();
                int studentCount = GetTotalStudentsTaught();

                lblManagedCourses.Text = courseCount.ToString();
                lblStudentsTaught.Text = studentCount.ToString();
            }
            catch
            {
                lblManagedCourses.Text = "0";
                lblStudentsTaught.Text = "0";
            }
        }
    }
}