using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;

namespace Student
{
    public partial class Courses : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["username"] == null)
                {
                    Response.Redirect("Student - Login.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                // Set username in sidebar - no database reading for name
                lblUserName.Text = Session["username"].ToString();

                LoadProfilePicture();
                LoadCourses();
            }
        }

        private void LoadProfilePicture()
        {
            string username = Session["username"].ToString();

            using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString))
            {
                try
                {
                    con.Open();
                    SqlCommand cmd = new SqlCommand("SELECT ProfilePicture FROM UserTable WHERE username = @username", con);
                    cmd.Parameters.AddWithValue("@username", username);

                    object result = cmd.ExecuteScalar();
                    string profilePicture = (result != null && result != DBNull.Value) ? result.ToString() : "";

                    SetProfilePicture(profilePicture);
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine("Error loading profile picture: " + ex.Message);
                    SetProfilePicture(""); // Use default on error
                }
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

        private void LoadCourses()
        {
            string username = Session["username"].ToString();

            using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString))
            {
                try
                {
                    con.Open();
                    string sql = @"
                        SELECT c.CourseID, c.Title, c.Description, c.InstructorName, c.ThumbnailPath,
                        CASE 
                            WHEN EXISTS (
                                SELECT 1 FROM dbo.CourseEnrollment e
                                INNER JOIN dbo.UserTable s ON e.StudentID = s.UserId
                                WHERE e.CourseID = c.CourseID AND s.username = @username
                            )
                            THEN 1 ELSE 0 
                        END AS IsEnrolled
                        FROM Courses c";

                    SqlCommand cmd = new SqlCommand(sql, con);
                    cmd.Parameters.AddWithValue("@username", username);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    rptCourses.DataSource = dt;
                    rptCourses.DataBind();
                }
                catch (Exception ex)
                {
                    pnlError.Visible = true;
                    lblError.Text = "Error loading courses: " + ex.Message;
                }
            }
        }

        protected void rptCourses_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int courseId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "Enroll")
            {
                EnrollStudentInCourse(courseId);
                LoadCourses();
                pnlSuccess.Visible = true;
                lblSuccess.Text = "Successfully enrolled in the course!";
            }
            else if (e.CommandName == "Continue")
            {
                Response.Redirect("Student - LearningCourse.aspx?courseId=" + courseId);
            }
        }

        private void EnrollStudentInCourse(int courseId)
        {
            string username = Session["username"]?.ToString();
            if (string.IsNullOrEmpty(username)) return;

            using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString))
            {
                try
                {
                    con.Open();
                    SqlCommand getStudentCmd = new SqlCommand("SELECT UserId FROM dbo.UserTable WHERE username = @username", con);
                    getStudentCmd.Parameters.AddWithValue("@username", username);
                    object result = getStudentCmd.ExecuteScalar();
                    if (result == null) return;

                    int studentId = Convert.ToInt32(result);

                    SqlCommand checkCmd = new SqlCommand("SELECT COUNT(*) FROM CourseEnrollment WHERE StudentID = @studentId AND CourseID = @courseId", con);
                    checkCmd.Parameters.AddWithValue("@studentId", studentId);
                    checkCmd.Parameters.AddWithValue("@courseId", courseId);
                    int count = (int)checkCmd.ExecuteScalar();

                    if (count == 0)
                    {
                        SqlCommand enrollCmd = new SqlCommand(@"
                            INSERT INTO CourseEnrollment (StudentID, CourseID, EnrollmentDate, Status, Progress)
                            VALUES (@studentId, @courseId, @date, 'Enrolled', 0)", con);

                        enrollCmd.Parameters.AddWithValue("@studentId", studentId);
                        enrollCmd.Parameters.AddWithValue("@courseId", courseId);
                        enrollCmd.Parameters.AddWithValue("@date", DateTime.Now);
                        enrollCmd.ExecuteNonQuery();
                    }
                    else
                    {
                        pnlError.Visible = true;
                        lblError.Text = "You are already enrolled in this course.";
                    }
                }
                catch (Exception ex)
                {
                    pnlError.Visible = true;
                    lblError.Text = "Enrollment failed: " + ex.Message;
                }
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Student - Login.aspx");
        }
    }
}