using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Lecture_Student__Update_
{
    public partial class Lecture___CourseDetails : System.Web.UI.Page
    {
        // Connection string for database access
        string connStr = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
        int courseId;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["username"] == null)
            {
                Response.Redirect("~/Lecture - Login.aspx");
                return;
            }

            if (!int.TryParse(Request.QueryString["courseId"], out courseId))
            {
                Response.Redirect("~/Lecture - Courses.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadUserData();
                LoadCourseInfo();
                PopulateLessonOrderDropdown();
                LoadCourseMaterials();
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
                using (SqlConnection conn = new SqlConnection(connStr))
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

        private void LoadCourseInfo()
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                string query = "SELECT Title, Description, InstructorName FROM Courses WHERE CourseID = @CourseID";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@CourseID", courseId);

                conn.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                if (reader.Read())
                {
                    lblTitle.Text = reader["Title"].ToString();
                    lblDescription.Text = reader["Description"].ToString();
                    lblInstructor.Text = reader["InstructorName"].ToString();
                }
            }
        }

        private void PopulateLessonOrderDropdown()
        {
            ddlLessonOrder.Items.Clear();

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                // Get existing lesson orders
                string query = "SELECT DISTINCT LessonOrder FROM CourseMaterial WHERE CourseID = @CourseID AND LessonOrder IS NOT NULL ORDER BY LessonOrder";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@CourseID", courseId);

                conn.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                List<int> existingOrders = new List<int>();
                while (reader.Read())
                {
                    existingOrders.Add(Convert.ToInt32(reader["LessonOrder"]));
                }
                reader.Close();

                // Add options for inserting between existing lessons
                ddlLessonOrder.Items.Add(new ListItem("Select Position", ""));

                if (existingOrders.Count == 0)
                {
                    ddlLessonOrder.Items.Add(new ListItem("Lesson 1", "1"));
                }
                else
                {
                    // Add option to insert at the beginning
                    ddlLessonOrder.Items.Add(new ListItem("Insert at Beginning", "0"));

                    // Add options for existing positions and between them
                    for (int i = 0; i < existingOrders.Count; i++)
                    {
                        ddlLessonOrder.Items.Add(new ListItem($"Lesson {existingOrders[i]}", existingOrders[i].ToString()));

                        // Add option to insert after this lesson
                        int nextOrder = (i + 1 < existingOrders.Count) ? existingOrders[i + 1] : existingOrders[i] + 1;
                        if (nextOrder > existingOrders[i] + 1)
                        {
                            ddlLessonOrder.Items.Add(new ListItem($"Insert after Lesson {existingOrders[i]}", (existingOrders[i] + 1).ToString()));
                        }
                    }

                    // Add option to insert at the end
                    int lastOrder = existingOrders.Max();
                    ddlLessonOrder.Items.Add(new ListItem($"Add at End (Lesson {lastOrder + 1})", (lastOrder + 1).ToString()));
                }
            }
        }

        private void LoadCourseMaterials()
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                string query = @"SELECT MaterialID, Title, Content, VideoPath, CreatedDate, LessonOrder 
                               FROM CourseMaterial 
                               WHERE CourseID = @CourseID 
                               ORDER BY LessonOrder, CreatedDate";

                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@CourseID", courseId);

                SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                adapter.Fill(dt);

                gvMaterials.DataSource = dt;
                gvMaterials.DataBind();
            }
        }

        protected void btnAddMaterial_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            if (string.IsNullOrWhiteSpace(txtTitle.Text))
            {
                ShowMessage("Title is required", false);
                return;
            }

            if (string.IsNullOrEmpty(ddlLessonOrder.SelectedValue))
            {
                ShowMessage("Please select a lesson position", false);
                return;
            }

            try
            {
                int selectedOrder = Convert.ToInt32(ddlLessonOrder.SelectedValue);

                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();

                    // If inserting at position 0 (beginning), shift all existing orders up
                    if (selectedOrder == 0)
                    {
                        string shiftQuery = "UPDATE CourseMaterial SET LessonOrder = LessonOrder + 1 WHERE CourseID = @CourseID";
                        SqlCommand shiftCmd = new SqlCommand(shiftQuery, conn);
                        shiftCmd.Parameters.AddWithValue("@CourseID", courseId);
                        shiftCmd.ExecuteNonQuery();
                        selectedOrder = 1; // Set to position 1 after shifting
                    }
                    // If inserting in between existing lessons, shift subsequent lessons
                    else
                    {
                        string checkQuery = "SELECT COUNT(*) FROM CourseMaterial WHERE CourseID = @CourseID AND LessonOrder >= @Order";
                        SqlCommand checkCmd = new SqlCommand(checkQuery, conn);
                        checkCmd.Parameters.AddWithValue("@CourseID", courseId);
                        checkCmd.Parameters.AddWithValue("@Order", selectedOrder);

                        int existingCount = (int)checkCmd.ExecuteScalar();

                        if (existingCount > 0)
                        {
                            string shiftQuery = "UPDATE CourseMaterial SET LessonOrder = LessonOrder + 1 WHERE CourseID = @CourseID AND LessonOrder >= @Order";
                            SqlCommand shiftCmd = new SqlCommand(shiftQuery, conn);
                            shiftCmd.Parameters.AddWithValue("@CourseID", courseId);
                            shiftCmd.Parameters.AddWithValue("@Order", selectedOrder);
                            shiftCmd.ExecuteNonQuery();
                        }
                    }

                    // Insert the new material
                    string query = @"INSERT INTO CourseMaterial (CourseID, Title, Content, VideoPath, LessonOrder, CreatedDate)
                                   VALUES (@CourseID, @Title, @Content, @VideoPath, @LessonOrder, GETDATE())";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);
                    cmd.Parameters.AddWithValue("@Title", txtTitle.Text.Trim());
                    cmd.Parameters.AddWithValue("@Content", string.IsNullOrWhiteSpace(txtContent.Text) ? (object)DBNull.Value : txtContent.Text.Trim());
                    cmd.Parameters.AddWithValue("@VideoPath", string.IsNullOrWhiteSpace(txtVideoPath.Text) ? (object)DBNull.Value : txtVideoPath.Text.Trim());
                    cmd.Parameters.AddWithValue("@LessonOrder", selectedOrder);

                    cmd.ExecuteNonQuery();
                }

                ShowMessage("Material added successfully!", true);
                ClearForm();
                PopulateLessonOrderDropdown(); // Refresh the dropdown
                LoadCourseMaterials();
            }
            catch (Exception ex)
            {
                ShowMessage("Error adding material: " + ex.Message, false);
            }
        }

        protected void btnUpdateMaterial_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            if (string.IsNullOrEmpty(hfMaterialID.Value))
            {
                ShowMessage("No material selected for update", false);
                return;
            }

            try
            {
                int materialId = Convert.ToInt32(hfMaterialID.Value);
                int newOrder = Convert.ToInt32(ddlLessonOrder.SelectedValue);

                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();

                    // Get current lesson order
                    string getCurrentOrderQuery = "SELECT LessonOrder FROM CourseMaterial WHERE MaterialID = @MaterialID";
                    SqlCommand getCurrentOrderCmd = new SqlCommand(getCurrentOrderQuery, conn);
                    getCurrentOrderCmd.Parameters.AddWithValue("@MaterialID", materialId);
                    int currentOrder = Convert.ToInt32(getCurrentOrderCmd.ExecuteScalar());

                    // Handle reordering if needed
                    if (currentOrder != newOrder)
                    {
                        HandleLessonReordering(conn, materialId, currentOrder, newOrder);
                    }

                    // Update the material
                    string query = @"UPDATE CourseMaterial 
                                   SET Title = @Title, Content = @Content, VideoPath = @VideoPath, LessonOrder = @LessonOrder 
                                   WHERE MaterialID = @MaterialID";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@Title", txtTitle.Text.Trim());
                    cmd.Parameters.AddWithValue("@Content", string.IsNullOrWhiteSpace(txtContent.Text) ? (object)DBNull.Value : txtContent.Text.Trim());
                    cmd.Parameters.AddWithValue("@VideoPath", string.IsNullOrWhiteSpace(txtVideoPath.Text) ? (object)DBNull.Value : txtVideoPath.Text.Trim());
                    cmd.Parameters.AddWithValue("@LessonOrder", newOrder);
                    cmd.Parameters.AddWithValue("@MaterialID", materialId);

                    cmd.ExecuteNonQuery();
                }

                ShowMessage("Material updated successfully!", true);
                ClearForm();
                PopulateLessonOrderDropdown();
                LoadCourseMaterials();
            }
            catch (Exception ex)
            {
                ShowMessage("Error updating material: " + ex.Message, false);
            }
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        private void HandleLessonReordering(SqlConnection conn, int materialId, int currentOrder, int newOrder)
        {
            if (newOrder < currentOrder)
            {
                // Moving up - shift materials down
                string shiftQuery = "UPDATE CourseMaterial SET LessonOrder = LessonOrder + 1 WHERE CourseID = @CourseID AND LessonOrder >= @NewOrder AND LessonOrder < @CurrentOrder AND MaterialID != @MaterialID";
                SqlCommand shiftCmd = new SqlCommand(shiftQuery, conn);
                shiftCmd.Parameters.AddWithValue("@CourseID", courseId);
                shiftCmd.Parameters.AddWithValue("@NewOrder", newOrder);
                shiftCmd.Parameters.AddWithValue("@CurrentOrder", currentOrder);
                shiftCmd.Parameters.AddWithValue("@MaterialID", materialId);
                shiftCmd.ExecuteNonQuery();
            }
            else
            {
                // Moving down - shift materials up
                string shiftQuery = "UPDATE CourseMaterial SET LessonOrder = LessonOrder - 1 WHERE CourseID = @CourseID AND LessonOrder > @CurrentOrder AND LessonOrder <= @NewOrder AND MaterialID != @MaterialID";
                SqlCommand shiftCmd = new SqlCommand(shiftQuery, conn);
                shiftCmd.Parameters.AddWithValue("@CourseID", courseId);
                shiftCmd.Parameters.AddWithValue("@CurrentOrder", currentOrder);
                shiftCmd.Parameters.AddWithValue("@NewOrder", newOrder);
                shiftCmd.Parameters.AddWithValue("@MaterialID", materialId);
                shiftCmd.ExecuteNonQuery();
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = isSuccess ? "alert-message alert-success" : "alert-message alert-error";
            lblMessage.Visible = true;
        }

        protected void gvMaterials_RowEditing(object sender, GridViewEditEventArgs e)
        {
            // Instead of inline editing, load the material data into the form above
            int materialId = Convert.ToInt32(gvMaterials.DataKeys[e.NewEditIndex].Value);
            LoadMaterialForEditing(materialId);

            // Don't set edit index - we're using the form above for editing
            // gvMaterials.EditIndex = e.NewEditIndex;
            // LoadCourseMaterials();
        }

        private void LoadMaterialForEditing(int materialId)
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                string query = "SELECT Title, Content, VideoPath, LessonOrder FROM CourseMaterial WHERE MaterialID = @MaterialID";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@MaterialID", materialId);

                conn.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                if (reader.Read())
                {
                    // Store all values before closing the reader
                    string title = reader["Title"].ToString();
                    string content = reader["Content"].ToString();
                    string videoPath = reader["VideoPath"].ToString();
                    string lessonOrder = reader["LessonOrder"].ToString();

                    reader.Close();

                    // Now populate the form controls
                    txtTitle.Text = title;
                    txtContent.Text = content;
                    txtVideoPath.Text = videoPath;
                    hfMaterialID.Value = materialId.ToString();

                    // Refresh dropdown and select current order
                    PopulateLessonOrderDropdown();
                    ddlLessonOrder.SelectedValue = lessonOrder;

                    // Show update buttons, hide add button
                    btnAddMaterial.Visible = false;
                    btnUpdateMaterial.Visible = true;
                    btnCancelEdit.Visible = true;

                    ShowMessage("Material loaded for editing", true);
                }
                else
                {
                    ShowMessage("Material not found", false);
                }
            }
        }

        protected void gvMaterials_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            GridViewRow row = gvMaterials.Rows[e.RowIndex];
            int materialId = Convert.ToInt32(gvMaterials.DataKeys[e.RowIndex].Value);

            // Get values from edit controls
            string title = ((TextBox)row.FindControl("txtEditTitle")).Text;
            string content = ((TextBox)row.FindControl("txtEditContent")).Text;
            string videoPath = ((TextBox)row.FindControl("txtEditVideoPath")).Text;
            string lessonOrderText = ((TextBox)row.FindControl("txtEditLessonOrder")).Text;

            int lessonOrder;
            if (!int.TryParse(lessonOrderText, out lessonOrder) || lessonOrder < 1)
            {
                // Handle invalid lesson order - you might want to show an error message
                return;
            }

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();

                // Get current lesson order
                string getCurrentOrderQuery = "SELECT LessonOrder FROM CourseMaterial WHERE MaterialID = @MaterialID";
                SqlCommand getCurrentOrderCmd = new SqlCommand(getCurrentOrderQuery, conn);
                getCurrentOrderCmd.Parameters.AddWithValue("@MaterialID", materialId);
                int currentOrder = Convert.ToInt32(getCurrentOrderCmd.ExecuteScalar());

                // If lesson order is changing, handle reordering
                if (currentOrder != lessonOrder)
                {
                    // Check if the new order already exists
                    string checkExistingQuery = "SELECT COUNT(*) FROM CourseMaterial WHERE CourseID = @CourseID AND LessonOrder = @NewOrder AND MaterialID != @MaterialID";
                    SqlCommand checkExistingCmd = new SqlCommand(checkExistingQuery, conn);
                    checkExistingCmd.Parameters.AddWithValue("@CourseID", courseId);
                    checkExistingCmd.Parameters.AddWithValue("@NewOrder", lessonOrder);
                    checkExistingCmd.Parameters.AddWithValue("@MaterialID", materialId);

                    int existingCount = (int)checkExistingCmd.ExecuteScalar();

                    if (existingCount > 0)
                    {
                        // Shift existing materials to make room
                        if (lessonOrder < currentOrder)
                        {
                            // Moving up - shift materials down
                            string shiftQuery = "UPDATE CourseMaterial SET LessonOrder = LessonOrder + 1 WHERE CourseID = @CourseID AND LessonOrder >= @NewOrder AND LessonOrder < @CurrentOrder";
                            SqlCommand shiftCmd = new SqlCommand(shiftQuery, conn);
                            shiftCmd.Parameters.AddWithValue("@CourseID", courseId);
                            shiftCmd.Parameters.AddWithValue("@NewOrder", lessonOrder);
                            shiftCmd.Parameters.AddWithValue("@CurrentOrder", currentOrder);
                            shiftCmd.ExecuteNonQuery();
                        }
                        else
                        {
                            // Moving down - shift materials up
                            string shiftQuery = "UPDATE CourseMaterial SET LessonOrder = LessonOrder - 1 WHERE CourseID = @CourseID AND LessonOrder > @CurrentOrder AND LessonOrder <= @NewOrder";
                            SqlCommand shiftCmd = new SqlCommand(shiftQuery, conn);
                            shiftCmd.Parameters.AddWithValue("@CourseID", courseId);
                            shiftCmd.Parameters.AddWithValue("@CurrentOrder", currentOrder);
                            shiftCmd.Parameters.AddWithValue("@NewOrder", lessonOrder);
                            shiftCmd.ExecuteNonQuery();
                        }
                    }
                }

                // Update the material
                string query = @"UPDATE CourseMaterial 
                               SET Title = @Title, Content = @Content, VideoPath = @VideoPath, LessonOrder = @LessonOrder 
                               WHERE MaterialID = @MaterialID";

                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@Title", title);
                cmd.Parameters.AddWithValue("@Content", string.IsNullOrWhiteSpace(content) ? (object)DBNull.Value : content);
                cmd.Parameters.AddWithValue("@VideoPath", string.IsNullOrWhiteSpace(videoPath) ? (object)DBNull.Value : videoPath);
                cmd.Parameters.AddWithValue("@LessonOrder", lessonOrder);
                cmd.Parameters.AddWithValue("@MaterialID", materialId);

                cmd.ExecuteNonQuery();
            }

            gvMaterials.EditIndex = -1;
            PopulateLessonOrderDropdown(); // Refresh dropdown after reordering
            LoadCourseMaterials();
        }

        protected void gvMaterials_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvMaterials.EditIndex = -1;
            LoadCourseMaterials();
        }

        protected void gvMaterials_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int materialId = Convert.ToInt32(gvMaterials.DataKeys[e.RowIndex].Value);

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();

                // Get the lesson order of the material being deleted
                string getOrderQuery = "SELECT LessonOrder FROM CourseMaterial WHERE MaterialID = @MaterialID";
                SqlCommand getOrderCmd = new SqlCommand(getOrderQuery, conn);
                getOrderCmd.Parameters.AddWithValue("@MaterialID", materialId);

                object result = getOrderCmd.ExecuteScalar();
                int deletedOrder = 0;

                if (result != null && result != DBNull.Value)
                {
                    deletedOrder = Convert.ToInt32(result);
                }

                // Delete the material
                string deleteQuery = "DELETE FROM CourseMaterial WHERE MaterialID = @MaterialID";
                SqlCommand deleteCmd = new SqlCommand(deleteQuery, conn);
                deleteCmd.Parameters.AddWithValue("@MaterialID", materialId);
                int deletedRows = deleteCmd.ExecuteNonQuery();

                // Only shift if we actually deleted something and it had a valid lesson order
                if (deletedRows > 0 && deletedOrder > 0)
                {
                    // Shift subsequent materials up to fill the gap
                    string shiftQuery = "UPDATE CourseMaterial SET LessonOrder = LessonOrder - 1 WHERE CourseID = @CourseID AND LessonOrder > @DeletedOrder";
                    SqlCommand shiftCmd = new SqlCommand(shiftQuery, conn);
                    shiftCmd.Parameters.AddWithValue("@CourseID", courseId);
                    shiftCmd.Parameters.AddWithValue("@DeletedOrder", deletedOrder);
                    shiftCmd.ExecuteNonQuery();
                }
            }

            ShowMessage("Material deleted successfully!", true);
            PopulateLessonOrderDropdown(); // Refresh dropdown after deletion
            LoadCourseMaterials();
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Lecture - Login.aspx");
        }

        private void ClearForm()
        {
            txtTitle.Text = "";
            txtContent.Text = "";
            txtVideoPath.Text = "";
            ddlLessonOrder.SelectedIndex = 0;
            hfMaterialID.Value = "";
            btnAddMaterial.Visible = true;
            btnUpdateMaterial.Visible = false;
            btnCancelEdit.Visible = false;
            lblMessage.Visible = false;
        }
    }
}