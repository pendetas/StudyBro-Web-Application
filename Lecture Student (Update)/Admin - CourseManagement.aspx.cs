using Student;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Lecture_Student_Update
{
    public partial class Admin___CourseManagement : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadAdminInfo();
                LoadLecturers();
                LoadCourses();
                PopulateFilterDropdown();
            }
        }

        private void LoadAdminInfo()
        {
            try
            {
                string adminUsername = Session["Username"]?.ToString();
                int adminUserId = 0;

                if (Session["UserID"] != null)
                {
                    int.TryParse(Session["UserID"].ToString(), out adminUserId);
                }

                if (!string.IsNullOrEmpty(adminUsername) || adminUserId > 0)
                {
                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        string query = "";
                        SqlCommand cmd;

                        if (!string.IsNullOrEmpty(adminUsername))
                        {
                            query = "SELECT FullName, ProfilePicture FROM UserTable WHERE Username = @Username AND UserType = 'Admin'";
                            cmd = new SqlCommand(query, conn);
                            cmd.Parameters.AddWithValue("@Username", adminUsername);
                        }
                        else
                        {
                            query = "SELECT FullName, ProfilePicture FROM UserTable WHERE UserId = @UserID AND UserType = 'Admin'";
                            cmd = new SqlCommand(query, conn);
                            cmd.Parameters.AddWithValue("@UserID", adminUserId);
                        }

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                string fullName = reader["FullName"].ToString();
                                string profilePicture = reader["ProfilePicture"] != DBNull.Value ? reader["ProfilePicture"].ToString() : "";

                                lblAdminName.Text = fullName;

                                // Handle profile picture
                                if (!string.IsNullOrEmpty(profilePicture))
                                {
                                    imgSidebarAvatar.ImageUrl = ResolveUrl(profilePicture);
                                    imgSidebarAvatar.Visible = true;
                                    defaultIconDiv.Visible = false;
                                }
                                else
                                {
                                    imgSidebarAvatar.Visible = false;
                                    defaultIconDiv.Visible = true;
                                }
                            }
                            else
                            {
                                lblAdminName.Text = "Admin User";
                                imgSidebarAvatar.Visible = false;
                                defaultIconDiv.Visible = true;
                            }
                        }
                    }
                }
                else
                {
                    // If no session, redirect to login
                    Response.Redirect("Admin - Login.aspx");
                }
            }
            catch (Exception ex)
            {
                // If error, display default admin name and icon
                lblAdminName.Text = "Admin User";
                imgSidebarAvatar.Visible = false;
                defaultIconDiv.Visible = true;
                ShowMessage("Error loading admin info: " + ex.Message, "error");
            }
        }

        private void LoadLecturers()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT UserId, FullName, Username FROM UserTable WHERE UserType = 'Lecturer' ORDER BY FullName";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            ddlLecturer.Items.Clear();
                            ddlLecturer.Items.Add(new ListItem("-- Select Lecturer --", ""));

                            while (reader.Read())
                            {
                                string lecturerName = reader["FullName"].ToString();
                                string userId = reader["UserId"].ToString();
                                ddlLecturer.Items.Add(new ListItem(lecturerName, userId));
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading lecturers: " + ex.Message, "error");
            }
        }

        private void LoadCourses()
        {
            try
            {
                string searchTerm = txtSearch.Text.Trim();
                string filterLecturer = ddlFilterLecturer.SelectedValue;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT c.CourseID, c.Title, c.Description, c.InstructorName, 
                               c.ThumbnailPath, c.LecturerID, u.FullName
                        FROM Courses c
                        LEFT JOIN UserTable u ON c.LecturerID = u.UserId
                        WHERE 1=1";

                    List<SqlParameter> parameters = new List<SqlParameter>();

                    if (!string.IsNullOrEmpty(searchTerm))
                    {
                        query += " AND (c.Title LIKE @SearchTerm OR u.FullName LIKE @SearchTerm OR c.InstructorName LIKE @SearchTerm)";
                        parameters.Add(new SqlParameter("@SearchTerm", "%" + searchTerm + "%"));
                    }

                    if (!string.IsNullOrEmpty(filterLecturer))
                    {
                        query += " AND c.LecturerID = @FilterLecturer";
                        parameters.Add(new SqlParameter("@FilterLecturer", filterLecturer));
                    }

                    query += " ORDER BY c.CourseID DESC";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddRange(parameters.ToArray());

                        conn.Open();
                        using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                        {
                            DataTable dt = new DataTable();
                            adapter.Fill(dt);
                            gvCourses.DataSource = dt;
                            gvCourses.DataBind();
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading courses: " + ex.Message, "error");
            }
        }

        private void PopulateFilterDropdown()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT UserId, FullName FROM UserTable WHERE UserType = 'Lecturer' ORDER BY FullName";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            ddlFilterLecturer.Items.Clear();
                            ddlFilterLecturer.Items.Add(new ListItem("-- All Lecturers --", ""));

                            while (reader.Read())
                            {
                                string lecturerName = reader["FullName"].ToString();
                                string userId = reader["UserId"].ToString();
                                ddlFilterLecturer.Items.Add(new ListItem(lecturerName, userId));
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading filter options: " + ex.Message, "error");
            }
        }

        protected void btnCreate_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                try
                {
                    string courseTitle = ddlCourseTitle.SelectedValue;
                    string lecturerId = ddlLecturer.SelectedValue;
                    string description = txtDescription.Text.Trim();
                    string thumbnailPath = "";

                    if (string.IsNullOrEmpty(courseTitle) || string.IsNullOrEmpty(lecturerId))
                    {
                        ShowMessage("Please fill in all required fields.", "error");
                        return;
                    }

                    // Check if course already exists for this lecturer
                    if (CourseExists(courseTitle, Convert.ToInt32(lecturerId)))
                    {
                        ShowMessage("This course already exists for the selected lecturer.", "error");
                        return;
                    }

                    // Handle file upload
                    if (fuThumbnail.HasFile)
                    {
                        thumbnailPath = SaveThumbnail();
                        if (string.IsNullOrEmpty(thumbnailPath))
                        {
                            ShowMessage("Error uploading thumbnail. Please try again.", "error");
                            return;
                        }
                    }

                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        string query = @"
                            INSERT INTO Courses (Title, Description, InstructorName, ThumbnailPath, LecturerID)
                            VALUES (@Title, @Description, @InstructorName, @ThumbnailPath, @LecturerID)";

                        using (SqlCommand cmd = new SqlCommand(query, conn))
                        {
                            cmd.Parameters.AddWithValue("@Title", courseTitle);
                            cmd.Parameters.AddWithValue("@Description", string.IsNullOrEmpty(description) ? (object)DBNull.Value : description);
                            cmd.Parameters.AddWithValue("@InstructorName", ddlLecturer.SelectedItem.Text); // Same as lecturer
                            cmd.Parameters.AddWithValue("@ThumbnailPath", string.IsNullOrEmpty(thumbnailPath) ? (object)DBNull.Value : thumbnailPath);
                            cmd.Parameters.AddWithValue("@LecturerID", lecturerId);

                            conn.Open();
                            int result = cmd.ExecuteNonQuery();

                            if (result > 0)
                            {
                                ShowMessage("Course created successfully!", "success");
                                ClearForm();
                                LoadCourses();
                            }
                            else
                            {
                                ShowMessage("Failed to create course. Please try again.", "error");
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    ShowMessage("Error creating course: " + ex.Message, "error");
                }
            }
        }

        private string SaveThumbnail()
        {
            try
            {
                if (fuThumbnail.HasFile)
                {
                    // Create uploads directory if it doesn't exist
                    string uploadsPath = Server.MapPath("~/uploads/thumbnails/");
                    if (!Directory.Exists(uploadsPath))
                    {
                        Directory.CreateDirectory(uploadsPath);
                    }

                    // Generate unique filename
                    string fileName = Guid.NewGuid().ToString() + Path.GetExtension(fuThumbnail.FileName);
                    string fullPath = Path.Combine(uploadsPath, fileName);

                    // Save the file
                    fuThumbnail.SaveAs(fullPath);

                    // Return relative path for database storage
                    return "~/uploads/thumbnails/" + fileName;
                }
                return "";
            }
            catch (Exception ex)
            {
                ShowMessage("Error saving thumbnail: " + ex.Message, "error");
                return "";
            }
        }

        protected void cvThumbnail_ServerValidate(object source, ServerValidateEventArgs args)
        {
            args.IsValid = true; // Default to valid

            if (fuThumbnail.HasFile)
            {
                string fileExtension = Path.GetExtension(fuThumbnail.FileName).ToLower();
                string[] allowedExtensions = { ".jpg", ".jpeg", ".png", ".gif", ".bmp", ".webp" };

                // Check file extension
                bool isValidExtension = false;
                foreach (string ext in allowedExtensions)
                {
                    if (fileExtension == ext)
                    {
                        isValidExtension = true;
                        break;
                    }
                }

                if (!isValidExtension)
                {
                    args.IsValid = false;
                    return;
                }

                // Check file size (limit to 5MB)
                if (fuThumbnail.PostedFile.ContentLength > 5 * 1024 * 1024)
                {
                    ((CustomValidator)source).ErrorMessage = "File size must be less than 5MB";
                    args.IsValid = false;
                    return;
                }

                // Check if it's actually an image by checking content type
                string contentType = fuThumbnail.PostedFile.ContentType.ToLower();
                string[] allowedContentTypes = { "image/jpeg", "image/jpg", "image/png", "image/gif", "image/bmp", "image/webp" };

                bool isValidContentType = false;
                foreach (string type in allowedContentTypes)
                {
                    if (contentType == type)
                    {
                        isValidContentType = true;
                        break;
                    }
                }

                if (!isValidContentType)
                {
                    ((CustomValidator)source).ErrorMessage = "Please select a valid image file";
                    args.IsValid = false;
                }
            }
        }

        protected void gvCourses_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DeleteCourse")
            {
                try
                {
                    int courseId = Convert.ToInt32(e.CommandArgument);

                    // Check if course has related materials before deleting
                    if (HasCourseMaterials(courseId))
                    {
                        ShowMessage("Cannot delete this course as it contains course materials. Please remove all course materials first.", "error");
                        return;
                    }

                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        string query = "DELETE FROM Courses WHERE CourseID = @CourseID";
                        using (SqlCommand cmd = new SqlCommand(query, conn))
                        {
                            cmd.Parameters.AddWithValue("@CourseID", courseId);

                            conn.Open();
                            int result = cmd.ExecuteNonQuery();

                            if (result > 0)
                            {
                                ShowMessage("Course deleted successfully!", "success");
                                LoadCourses();
                            }
                            else
                            {
                                ShowMessage("Failed to delete course.", "error");
                            }
                        }
                    }
                }
                catch (SqlException ex)
                {
                    // Handle foreign key constraint violations
                    if (ex.Number == 547) // Foreign key constraint error
                    {
                        ShowMessage("Cannot delete this course as it is currently being used. Please remove all related course materials and enrollments first.", "error");
                    }
                    else
                    {
                        ShowMessage("Error deleting course: " + ex.Message, "error");
                    }
                }
                catch (Exception ex)
                {
                    ShowMessage("Error deleting course: " + ex.Message, "error");
                }
            }
        }

        private bool HasCourseMaterials(int courseId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT COUNT(*) FROM CourseMaterial WHERE CourseID = @CourseID";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CourseID", courseId);
                        conn.Open();
                        int count = (int)cmd.ExecuteScalar();
                        return count > 0;
                    }
                }
            }
            catch
            {
                return true; // If error checking, assume materials exist to be safe
            }
        }

        private bool CourseExists(string courseTitle, int lecturerId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT COUNT(*) FROM Courses WHERE Title = @Title AND LecturerID = @LecturerID";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@Title", courseTitle);
                        cmd.Parameters.AddWithValue("@LecturerID", lecturerId);

                        conn.Open();
                        int count = (int)cmd.ExecuteScalar();
                        return count > 0;
                    }
                }
            }
            catch
            {
                return false;
            }
        }

        private void ClearForm()
        {
            ddlCourseTitle.SelectedIndex = 0;
            ddlLecturer.SelectedIndex = 0;
            txtDescription.Text = "";
            // Clear file upload by resetting the form section
            ScriptManager.RegisterStartupScript(this, GetType(), "clearFileUpload",
                "document.getElementById('thumbnailPreview').style.display = 'none';", true);
        }

        private void ShowMessage(string message, string type)
        {
            string cssClass = type == "success" ? "text-success" : "text-danger";
            string icon = type == "success" ? "fas fa-check-circle" : "fas fa-exclamation-circle";

            lblMessage.Text = $"<i class='{icon}'></i> {message}";
            lblMessage.CssClass = cssClass + " fw-bold";
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            LoadCourses();
        }

        protected void ddlFilterLecturer_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadCourses();
        }

        protected string GetThumbnailUrl(object thumbnailPath)
        {
            try
            {
                if (thumbnailPath != null && !string.IsNullOrEmpty(thumbnailPath.ToString()))
                {
                    string path = thumbnailPath.ToString();

                    // If the path starts with ~/, it's already a virtual path
                    if (path.StartsWith("~/"))
                    {
                        return ResolveUrl(path);
                    }
                    // If it's just a filename, assume it's in the uploads/thumbnails folder
                    else if (!path.Contains("/") && !path.Contains("\\"))
                    {
                        return ResolveUrl("~/uploads/thumbnails/" + path);
                    }
                    // Otherwise, assume it's a relative path and make it virtual
                    else
                    {
                        return ResolveUrl("~/" + path.TrimStart('/'));
                    }
                }
                else
                {
                    // Return a default placeholder image if no thumbnail exists
                    return ResolveUrl("~/images/default-course-thumbnail.png");
                }
            }
            catch (Exception)
            {
                // Return default image if there's any error
                return ResolveUrl("~/images/default-course-thumbnail.png");
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            try
            {
                // Clear all session data
                Session.Clear();
                Session.Abandon();

                // Redirect to login page
                Response.Redirect("Admin - Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                // If redirect fails, try alternative method
                Response.Write("<script>window.location='Admin - Login.aspx';</script>");
            }
        }
    }
}