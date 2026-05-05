using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Lecture___Students
{
    public partial class Lecture___Courses : System.Web.UI.Page
    {
        // Connection string for database access
        string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["username"] == null)
            {
                Response.Redirect("Lecture - Login.aspx", false);
                return;
            }

            if (!IsPostBack)
            {
                LoadUserData();
                LoadCourses();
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

        private void LoadCourses()
        {
            try
            {
                string username = Session["username"].ToString();

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();

                    // Step 1: Get Lecturer ID from UserTable
                    SqlCommand getIdCmd = new SqlCommand("SELECT UserId FROM UserTable WHERE username = @username", con);
                    getIdCmd.Parameters.AddWithValue("@username", username);
                    object lecturerIdObj = getIdCmd.ExecuteScalar();

                    // Check if lecturer exists
                    if (lecturerIdObj == null)
                    {
                        pnlError.Visible = true;
                        lblError.Text = $"Lecturer with username '{username}' not found in UserTable.";
                        return;
                    }

                    int lecturerId = Convert.ToInt32(lecturerIdObj);

                    // Step 2: Get courses assigned to this lecturer
                    SqlCommand cmd = new SqlCommand(@"
                        SELECT CourseID, Title, Description, InstructorName, ThumbnailPath
                        FROM Courses
                        WHERE LecturerID = @lecturerId", con);
                    cmd.Parameters.AddWithValue("@lecturerId", lecturerId);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    // Check if courses were found
                    if (dt.Rows.Count == 0)
                    {
                        pnlError.Visible = true;
                        lblError.Text = $"No courses assigned to lecturer ID {lecturerId} (username: {username}).";

                        // Optional: Show how many total courses exist in database
                        SqlCommand countCmd = new SqlCommand("SELECT COUNT(*) FROM Courses", con);
                        int totalCourses = Convert.ToInt32(countCmd.ExecuteScalar());
                        lblError.Text += $" Total courses in database: {totalCourses}";
                        return;
                    }

                    // Success: Display courses
                    pnlSuccess.Visible = true;
                    lblSuccess.Text = $"Found {dt.Rows.Count} course(s) assigned to {username} (Lecturer ID: {lecturerId}).";

                    rptCourses.DataSource = dt;
                    rptCourses.DataBind();
                }
            }
            catch (Exception ex)
            {
                pnlError.Visible = true;
                lblError.Text = "Error loading courses: " + ex.Message;

                // Log detailed error for debugging
                System.Diagnostics.Debug.WriteLine($"LoadCourses Error: {ex.Message}");
                System.Diagnostics.Debug.WriteLine($"Stack Trace: {ex.StackTrace}");
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Lecture - Login.aspx", false);
        }
    }
}