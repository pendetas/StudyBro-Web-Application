using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;

namespace Lecture_Student_Update
{
    public partial class ForumPostDetails : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
        private int currentPostId;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Check if user is logged in using the same session structure as Admin Forum
                if (Session["username"] == null)
                {
                    // Redirect based on user type or default to Student login
                    string userType = Session["userType"]?.ToString();
                    if (userType == "Admin")
                    {
                        Response.Redirect("Admin - Login.aspx");
                    }
                    else if (userType == "Lecturer")
                    {
                        Response.Redirect("Lecturer - Login.aspx");
                    }
                    else
                    {
                        Response.Redirect("Student - Login.aspx");
                    }
                    return;
                }

                // Get post ID from query string
                if (Request.QueryString["postid"] != null && int.TryParse(Request.QueryString["postid"], out currentPostId))
                {
                    ViewState["PostID"] = currentPostId;
                    LoadPostDetails();
                    LoadComments();
                    LoadSidebarProfile(); // Load sidebar profile
                    LoadImageManagement(); // Load image management section
                }
                else
                {
                    ShowError();
                }
            }
            else
            {
                // Restore post ID from ViewState
                if (ViewState["PostID"] != null)
                {
                    currentPostId = (int)ViewState["PostID"];
                }
            }

            // Add debug information
            System.Diagnostics.Debug.WriteLine($"Page_Load - IsPostBack: {IsPostBack}, PostID: {currentPostId}");
        }

        // Helper method to find controls recursively
        private Control FindControlRecursive(Control rootControl, string controlID)
        {
            if (rootControl.ID == controlID)
                return rootControl;

            foreach (Control control in rootControl.Controls)
            {
                Control foundControl = FindControlRecursive(control, controlID);
                if (foundControl != null)
                    return foundControl;
            }
            return null;
        }

        // Load sidebar profile information
        private void LoadSidebarProfile()
        {
            try
            {
                // Get the current user's ID from session
                string currentUserId = Session["userId"]?.ToString();

                if (!string.IsNullOrEmpty(currentUserId))
                {
                    using (SqlConnection con = new SqlConnection(connectionString))
                    {
                        string query = "SELECT FullName, Username, ProfilePicture FROM [dbo].[UserTable] WHERE UserId = @UserId";
                        using (SqlCommand cmd = new SqlCommand(query, con))
                        {
                            cmd.Parameters.AddWithValue("@UserId", currentUserId);
                            con.Open();

                            using (SqlDataReader reader = cmd.ExecuteReader())
                            {
                                if (reader.Read())
                                {
                                    // Set the username in the sidebar
                                    string fullName = reader["FullName"]?.ToString();
                                    string username = reader["Username"]?.ToString();

                                    // Use FullName if available, otherwise use Username
                                    string displayName = !string.IsNullOrEmpty(fullName) ? fullName : username;

                                    // Update the sidebar username label (if exists)
                                    Label lblAdminName = FindControlRecursive(this, "lblAdminName") as Label;
                                    if (lblAdminName != null)
                                    {
                                        lblAdminName.Text = displayName;
                                    }

                                    // Update profile picture if available
                                    string profilePicture = reader["ProfilePicture"]?.ToString();

                                    // Find the profile image and icon elements
                                    Image imgSidebarAvatar = FindControlRecursive(this, "imgSidebarAvatar") as Image;
                                    HtmlGenericControl defaultIconDiv = FindControlRecursive(this, "defaultIconDiv") as HtmlGenericControl;

                                    if (!string.IsNullOrEmpty(profilePicture))
                                    {
                                        // Show profile picture, hide default icon
                                        if (imgSidebarAvatar != null)
                                        {
                                            imgSidebarAvatar.ImageUrl = profilePicture;
                                            imgSidebarAvatar.Visible = true;
                                        }
                                        if (defaultIconDiv != null)
                                        {
                                            defaultIconDiv.Visible = false;
                                        }
                                    }
                                    else
                                    {
                                        // Show default icon, hide profile picture
                                        if (imgSidebarAvatar != null)
                                        {
                                            imgSidebarAvatar.Visible = false;
                                        }
                                        if (defaultIconDiv != null)
                                        {
                                            defaultIconDiv.Visible = true;
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Load sidebar profile error: " + ex.ToString());
            }
        }

        private void LoadPostDetails()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT fp.PostID, fp.Title, fp.Content, fp.Category, fp.PostDate, fp.Likes, fp.Comments, fp.UserID,
                               ut.Username, ut.profilePicture,
                               (SELECT COUNT(*) FROM ForumLikes fl WHERE fl.PostID = fp.PostID AND fl.UserID = @CurrentUserID) as UserLiked
                        FROM ForumPosts fp
                        INNER JOIN UserTable ut ON fp.UserID = ut.UserId
                        WHERE fp.PostID = @PostID AND fp.IsActive = 1";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@PostID", currentPostId);
                        // Use Session["userId"] instead of Session["UserID"]
                        cmd.Parameters.AddWithValue("@CurrentUserID", Session["userId"] ?? 0);

                        conn.Open();
                        SqlDataReader reader = cmd.ExecuteReader();

                        if (reader.Read())
                        {
                            // Display post details
                            lblTitle.Text = reader["Title"].ToString();
                            lblContent.Text = reader["Content"].ToString().Replace("\n", "<br/>");
                            lblUsername.Text = reader["Username"].ToString();
                            lblCategory.Text = reader["Category"].ToString();
                            lblPostDate.Text = Convert.ToDateTime(reader["PostDate"]).ToString("MMM dd, yyyy HH:mm");
                            lblLikes.Text = reader["Likes"].ToString();
                            lblComments.Text = reader["Comments"].ToString();

                            // Load poster's profile picture
                            LoadPosterProfilePicture(reader["profilePicture"], reader["Username"].ToString());

                            // Set edit form values
                            txtEditTitle.Text = reader["Title"].ToString();
                            txtEditContent.Text = reader["Content"].ToString();

                            // Safely set category dropdown value
                            string categoryValue = reader["Category"].ToString();
                            ListItem categoryItem = ddlEditCategory.Items.FindByValue(categoryValue);
                            if (categoryItem != null)
                            {
                                ddlEditCategory.SelectedValue = categoryValue;
                            }
                            else
                            {
                                // Add the category if it doesn't exist
                                ddlEditCategory.Items.Add(new ListItem(categoryValue, categoryValue));
                                ddlEditCategory.SelectedValue = categoryValue;
                            }

                            // Show edit and manage images buttons only if current user is the post author
                            if (Session["userId"] != null)
                            {
                                int postUserId = Convert.ToInt32(reader["UserID"]);
                                int currentUserId = Convert.ToInt32(Session["userId"]);

                                // Only show edit and image management buttons if current user is the post author
                                if (postUserId == currentUserId)
                                {
                                    btnEdit.Visible = true;
                                    pnlImageManagement.Visible = true;
                                }
                            }

                            // Set like button text and style
                            bool userLiked = Convert.ToInt32(reader["UserLiked"]) > 0;
                            if (userLiked)
                            {
                                btnLike.Text = "❤ Liked";
                                btnLike.CssClass = "btn-like liked";
                            }
                            else
                            {
                                btnLike.Text = "👍 Like";
                                btnLike.CssClass = "btn-like";
                            }

                            // Load post images
                            LoadPostImages();
                        }
                        else
                        {
                            ShowError();
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading post details: " + ex.Message, false);
            }
        }

        private void LoadPosterProfilePicture(object profilePicture, string username)
        {
            try
            {
                // Create profile picture section in post header
                var postInfo = FindControlRecursive(Page, "post-info") as HtmlGenericControl;

                // Create a profile picture container in the post-meta section
                string profileHtml = "";

                if (profilePicture != DBNull.Value && !string.IsNullOrEmpty(profilePicture.ToString()))
                {
                    string profilePicPath = profilePicture.ToString();
                    string fullPath = Server.MapPath(profilePicPath);

                    if (File.Exists(fullPath))
                    {
                        profileHtml = $@"
                            <div class='poster-avatar' style='width: 60px; height: 60px; border-radius: 50%; overflow: hidden; margin-right: 15px; border: 3px solid #e2e8f0;'>
                                <img src='{ResolveUrl(profilePicPath)}' alt='{username}' style='width: 100%; height: 100%; object-fit: cover;' />
                            </div>";
                    }
                    else
                    {
                        // Default avatar if file doesn't exist
                        profileHtml = $@"
                            <div class='poster-avatar' style='width: 60px; height: 60px; border-radius: 50%; background: #f3f4f6; display: flex; align-items: center; justify-content: center; margin-right: 15px; border: 3px solid #e2e8f0;'>
                                <i class='fas fa-user' style='font-size: 24px; color: #9ca3af;'></i>
                            </div>";
                    }
                }
                else
                {
                    // Default avatar if no profile picture
                    profileHtml = $@"
                        <div class='poster-avatar' style='width: 60px; height: 60px; border-radius: 50%; background: #f3f4f6; display: flex; align-items: center; justify-content: center; margin-right: 15px; border: 3px solid #e2e8f0;'>
                            <i class='fas fa-user' style='font-size: 24px; color: #9ca3af;'></i>
                        </div>";
                }

                // Add the profile picture HTML to the page
                string script = $@"
                    <script type='text/javascript'>
                        document.addEventListener('DOMContentLoaded', function() {{
                            var postInfo = document.querySelector('.post-info');
                            if (postInfo && !document.querySelector('.poster-avatar')) {{
                                postInfo.insertAdjacentHTML('afterbegin', '{profileHtml.Replace("'", "\\'")}');
                            }}
                        }});
                    </script>";

                ClientScript.RegisterStartupScript(this.GetType(), "addProfilePic", script);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading poster profile picture: " + ex.Message);
            }
        }

        private void LoadPostImages()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT ImagePath, ImageName FROM ForumPostImages WHERE PostID = @PostID AND IsActive = 1";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@PostID", currentPostId);
                        conn.Open();
                        SqlDataReader reader = cmd.ExecuteReader();

                        postImages.Controls.Clear();
                        bool hasImages = false;

                        while (reader.Read())
                        {
                            hasImages = true;
                            string imagePath = reader["ImagePath"].ToString();
                            string imageName = reader["ImageName"].ToString();

                            // Ensure the file exists before creating img tag
                            string physicalPath = Server.MapPath(imagePath);
                            if (File.Exists(physicalPath))
                            {
                                HtmlGenericControl img = new HtmlGenericControl("img");
                                img.Attributes["src"] = ResolveUrl(imagePath);
                                img.Attributes["alt"] = imageName;
                                img.Attributes["title"] = imageName;
                                img.Attributes["onclick"] = $"openImageModal('{ResolveUrl(imagePath)}')";
                                img.Attributes["style"] = @"
                                    max-width: 200px; 
                                    max-height: 200px; 
                                    object-fit: cover; 
                                    margin: 5px; 
                                    border-radius: 8px; 
                                    cursor: pointer; 
                                    border: 2px solid #e9ecef;
                                    transition: transform 0.3s ease;";

                                img.Attributes["onmouseover"] = "this.style.transform='scale(1.05)'";
                                img.Attributes["onmouseout"] = "this.style.transform='scale(1)'";

                                postImages.Controls.Add(img);
                            }
                        }

                        postImages.Visible = hasImages;
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading images: {ex.Message}");
            }
        }

        // Load image management section for post owner
        private void LoadImageManagement()
        {
            try
            {
                System.Diagnostics.Debug.WriteLine($"LoadImageManagement called for PostID: {currentPostId}");

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT ImageID, ImagePath, ImageName FROM ForumPostImages WHERE PostID = @PostID AND IsActive = 1 ORDER BY UploadDate DESC";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@PostID", currentPostId);
                        conn.Open();
                        DataTable dt = new DataTable();
                        SqlDataAdapter da = new SqlDataAdapter(cmd);
                        da.Fill(dt);

                        System.Diagnostics.Debug.WriteLine($"Found {dt.Rows.Count} images for management");

                        rptImageManagement.DataSource = dt;
                        rptImageManagement.DataBind();

                        // Show/hide the no images message
                        lblNoImages.Visible = dt.Rows.Count == 0;

                        System.Diagnostics.Debug.WriteLine($"lblNoImages.Visible set to: {lblNoImages.Visible}");
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error loading image management: {ex.Message}");
                ShowMessage("Error loading image management: " + ex.Message, false);
            }
        }

        private void LoadComments()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT fc.CommentID, fc.Content, fc.CommentDate, fc.UserID,
                               ut.Username, ut.profilePicture
                        FROM ForumComments fc
                        INNER JOIN UserTable ut ON fc.UserID = ut.UserId
                        WHERE fc.PostID = @PostID AND fc.IsActive = 1
                        ORDER BY fc.CommentDate ASC";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@PostID", currentPostId);

                        conn.Open();
                        DataTable dt = new DataTable();
                        SqlDataAdapter da = new SqlDataAdapter(cmd);
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptComments.DataSource = dt;
                            rptComments.DataBind();
                            lblNoComments.Visible = false;
                        }
                        else
                        {
                            rptComments.DataSource = null;
                            rptComments.DataBind();
                            lblNoComments.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading comments: " + ex.Message, false);
            }
        }

        protected void btnLike_Click(object sender, EventArgs e)
        {
            try
            {
                if (Session["userId"] == null)
                {
                    ShowMessage("Please log in to like posts.", false);
                    return;
                }

                int userId = Convert.ToInt32(Session["userId"]);

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    using (SqlTransaction transaction = conn.BeginTransaction())
                    {
                        try
                        {
                            // Check if user already liked this post
                            string checkQuery = "SELECT COUNT(*) FROM ForumLikes WHERE PostID = @PostID AND UserID = @UserID";
                            bool alreadyLiked;

                            using (SqlCommand checkCmd = new SqlCommand(checkQuery, conn, transaction))
                            {
                                checkCmd.Parameters.AddWithValue("@PostID", currentPostId);
                                checkCmd.Parameters.AddWithValue("@UserID", userId);
                                alreadyLiked = Convert.ToInt32(checkCmd.ExecuteScalar()) > 0;
                            }

                            if (alreadyLiked)
                            {
                                // Unlike the post
                                string unlikeQuery = "DELETE FROM ForumLikes WHERE PostID = @PostID AND UserID = @UserID";
                                using (SqlCommand unlikeCmd = new SqlCommand(unlikeQuery, conn, transaction))
                                {
                                    unlikeCmd.Parameters.AddWithValue("@PostID", currentPostId);
                                    unlikeCmd.Parameters.AddWithValue("@UserID", userId);
                                    unlikeCmd.ExecuteNonQuery();
                                }

                                // Decrease like count
                                string updateQuery = "UPDATE ForumPosts SET Likes = Likes - 1 WHERE PostID = @PostID AND Likes > 0";
                                using (SqlCommand updateCmd = new SqlCommand(updateQuery, conn, transaction))
                                {
                                    updateCmd.Parameters.AddWithValue("@PostID", currentPostId);
                                    updateCmd.ExecuteNonQuery();
                                }
                            }
                            else
                            {
                                // Like the post
                                string likeQuery = "INSERT INTO ForumLikes (PostID, UserID, LikeDate) VALUES (@PostID, @UserID, GETDATE())";
                                using (SqlCommand likeCmd = new SqlCommand(likeQuery, conn, transaction))
                                {
                                    likeCmd.Parameters.AddWithValue("@PostID", currentPostId);
                                    likeCmd.Parameters.AddWithValue("@UserID", userId);
                                    likeCmd.ExecuteNonQuery();
                                }

                                // Increase like count
                                string updateQuery = "UPDATE ForumPosts SET Likes = Likes + 1 WHERE PostID = @PostID";
                                using (SqlCommand updateCmd = new SqlCommand(updateQuery, conn, transaction))
                                {
                                    updateCmd.Parameters.AddWithValue("@PostID", currentPostId);
                                    updateCmd.ExecuteNonQuery();
                                }
                            }

                            transaction.Commit();
                            LoadPostDetails(); // Refresh to show updated like status
                        }
                        catch (Exception)
                        {
                            transaction.Rollback();
                            throw;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error updating like: " + ex.Message, false);
            }
        }

        protected void btnEdit_Click(object sender, EventArgs e)
        {
            try
            {
                pnlEditMode.Visible = true;
                pnlViewMode.Visible = false;

                // Ensure the edit panel updates properly
                pnlEditMode.DataBind();

                System.Diagnostics.Debug.WriteLine("Edit mode activated successfully");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error in btnEdit_Click: {ex.Message}");
                ShowMessage("Error switching to edit mode: " + ex.Message, false);
            }
        }

        protected void btnSaveEdit_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                try
                {
                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        conn.Open();
                        using (SqlTransaction transaction = conn.BeginTransaction())
                        {
                            try
                            {
                                // Update post details
                                string query = @"
                            UPDATE ForumPosts 
                            SET Title = @Title, Content = @Content, Category = @Category
                            WHERE PostID = @PostID";

                                using (SqlCommand cmd = new SqlCommand(query, conn, transaction))
                                {
                                    cmd.Parameters.AddWithValue("@Title", txtEditTitle.Text.Trim());
                                    cmd.Parameters.AddWithValue("@Content", txtEditContent.Text.Trim());
                                    cmd.Parameters.AddWithValue("@Category", ddlEditCategory.SelectedValue);
                                    cmd.Parameters.AddWithValue("@PostID", currentPostId);
                                    int rowsAffected = cmd.ExecuteNonQuery();

                                    if (rowsAffected > 0)
                                    {
                                        transaction.Commit();

                                        // Switch back to view mode
                                        pnlEditMode.Visible = false;
                                        pnlViewMode.Visible = true;

                                        // Refresh all relevant data
                                        LoadPostDetails();
                                        LoadComments();
                                        LoadImageManagement();
                                        LoadSidebarProfile();

                                        // Show success message
                                        ShowMessage("Post updated successfully!", true);

                                        // Force page refresh using JavaScript
                                        string script = @"
                                    <script type='text/javascript'>
                                        setTimeout(function() {
                                            window.location.href = window.location.href;
                                        }, 1000);
                                    </script>";
                                        ClientScript.RegisterStartupScript(this.GetType(), "refreshPage", script);
                                    }
                                    else
                                    {
                                        transaction.Rollback();
                                        ShowMessage("No changes were made to the post.", false);
                                    }
                                }
                            }
                            catch (Exception)
                            {
                                transaction.Rollback();
                                throw;
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"Error in btnSaveEdit_Click: {ex.Message}");
                    ShowMessage("Error updating post: " + ex.Message, false);
                }
            }
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            pnlEditMode.Visible = false;
            pnlViewMode.Visible = true;
            LoadPostDetails(); // Reload original values
        }

        // New method to handle image uploads
        protected void btnUploadImages_Click(object sender, EventArgs e)
        {
            try
            {
                System.Diagnostics.Debug.WriteLine("Upload button clicked");

                // Check if files are selected
                if (fuPostImages.HasFile || (fuPostImages.PostedFiles != null && fuPostImages.PostedFiles.Count > 0))
                {
                    var filesToProcess = new List<HttpPostedFile>();

                    // Handle both single and multiple file scenarios
                    if (fuPostImages.HasFile)
                    {
                        filesToProcess.Add(fuPostImages.PostedFile);
                    }

                    if (fuPostImages.PostedFiles != null && fuPostImages.PostedFiles.Count > 0)
                    {
                        foreach (HttpPostedFile file in fuPostImages.PostedFiles)
                        {
                            if (file != null && file.ContentLength > 0 && !filesToProcess.Contains(file))
                            {
                                filesToProcess.Add(file);
                            }
                        }
                    }

                    System.Diagnostics.Debug.WriteLine($"Files to process: {filesToProcess.Count}");

                    if (filesToProcess.Count == 0)
                    {
                        ShowMessage("No valid files selected for upload.", false);
                        return;
                    }

                    string uploadPath = Server.MapPath("~/Uploads/ForumImages/");
                    if (!Directory.Exists(uploadPath))
                    {
                        Directory.CreateDirectory(uploadPath);
                        System.Diagnostics.Debug.WriteLine($"Created directory: {uploadPath}");
                    }

                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        conn.Open();
                        using (SqlTransaction transaction = conn.BeginTransaction())
                        {
                            try
                            {
                                int uploadedCount = 0;
                                foreach (HttpPostedFile file in filesToProcess)
                                {
                                    if (file != null && file.ContentLength > 0)
                                    {
                                        System.Diagnostics.Debug.WriteLine($"Processing file: {file.FileName}, Size: {file.ContentLength}");

                                        // Validate file
                                        if (ValidateImageFile(file))
                                        {
                                            string fileName = GenerateUniqueFileName(file.FileName);
                                            string filePath = Path.Combine(uploadPath, fileName);
                                            string relativePath = "~/Uploads/ForumImages/" + fileName;

                                            // Save file
                                            file.SaveAs(filePath);
                                            System.Diagnostics.Debug.WriteLine($"File saved: {filePath}");

                                            // Insert image record
                                            string insertImageQuery = @"
                                        INSERT INTO ForumPostImages (PostID, ImagePath, ImageName, ImageSize, UploadDate, IsActive)
                                        VALUES (@PostID, @ImagePath, @ImageName, @ImageSize, GETDATE(), 1)";

                                            using (SqlCommand imgCmd = new SqlCommand(insertImageQuery, conn, transaction))
                                            {
                                                imgCmd.Parameters.AddWithValue("@PostID", currentPostId);
                                                imgCmd.Parameters.AddWithValue("@ImagePath", relativePath);
                                                imgCmd.Parameters.AddWithValue("@ImageName", Path.GetFileName(file.FileName));
                                                imgCmd.Parameters.AddWithValue("@ImageSize", file.ContentLength);
                                                imgCmd.ExecuteNonQuery();
                                            }
                                            uploadedCount++;
                                        }
                                        else
                                        {
                                            transaction.Rollback();
                                            ShowMessage($"Invalid image file: {file.FileName}. Only JPG, PNG, GIF, and BMP files under 2MB are allowed.", false);
                                            return;
                                        }
                                    }
                                }

                                transaction.Commit();
                                System.Diagnostics.Debug.WriteLine($"Transaction committed. Uploaded {uploadedCount} files");

                                if (uploadedCount > 0)
                                {
                                    ShowMessage($"{uploadedCount} image(s) uploaded successfully!", true);

                                    // Refresh all image displays
                                    LoadPostImages();
                                    LoadImageManagement();
                                }
                                else
                                {
                                    ShowMessage("No files were uploaded.", false);
                                }

                                System.Diagnostics.Debug.WriteLine("Upload completed successfully");
                            }
                            catch (Exception ex)
                            {
                                transaction.Rollback();
                                System.Diagnostics.Debug.WriteLine($"Transaction error: {ex.Message}");
                                throw;
                            }
                        }
                    }
                }
                else
                {
                    System.Diagnostics.Debug.WriteLine("No files selected");
                    ShowMessage("Please select at least one image to upload.", false);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Upload error: {ex.Message}");
                ShowMessage("Error uploading images: " + ex.Message, false);
            }
        }

        // Handle image deletion from repeater
        protected void rptImageManagement_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteImage")
            {
                try
                {
                    int imageId = Convert.ToInt32(e.CommandArgument);
                    System.Diagnostics.Debug.WriteLine($"Deleting image ID: {imageId}");

                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        conn.Open();

                        // Get image path before deleting for potential file cleanup
                        string getPathQuery = "SELECT ImagePath FROM ForumPostImages WHERE ImageID = @ImageID AND IsActive = 1";
                        string imagePath = "";

                        using (SqlCommand getCmd = new SqlCommand(getPathQuery, conn))
                        {
                            getCmd.Parameters.AddWithValue("@ImageID", imageId);
                            object result = getCmd.ExecuteScalar();
                            if (result != null)
                            {
                                imagePath = result.ToString();
                            }
                        }

                        // Soft delete the image record
                        string deleteQuery = "UPDATE ForumPostImages SET IsActive = 0 WHERE ImageID = @ImageID";
                        using (SqlCommand cmd = new SqlCommand(deleteQuery, conn))
                        {
                            cmd.Parameters.AddWithValue("@ImageID", imageId);
                            int rowsAffected = cmd.ExecuteNonQuery();

                            if (rowsAffected > 0)
                            {
                                // Optional: Delete the physical file
                                try
                                {
                                    if (!string.IsNullOrEmpty(imagePath))
                                    {
                                        string physicalPath = Server.MapPath(imagePath);
                                        if (File.Exists(physicalPath))
                                        {
                                            File.Delete(physicalPath);
                                            System.Diagnostics.Debug.WriteLine($"Physical file deleted: {physicalPath}");
                                        }
                                    }
                                }
                                catch (Exception fileEx)
                                {
                                    System.Diagnostics.Debug.WriteLine($"Error deleting physical file: {fileEx.Message}");
                                }

                                ShowMessage("Image deleted successfully!", true);

                                // Refresh all image displays
                                LoadPostImages();
                                LoadImageManagement();

                                System.Diagnostics.Debug.WriteLine("Image deleted and displays refreshed");
                            }
                            else
                            {
                                ShowMessage("Image not found or already deleted.", false);
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"Delete error: {ex.Message}");
                    ShowMessage("Error deleting image: " + ex.Message, false);
                }
            }
        }

        private void ShowError()
        {
            pnlPostDetails.Visible = false;
            pnlError.Visible = true;
        }

        protected void btnAddComment_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                try
                {
                    if (Session["userId"] == null)
                    {
                        ShowMessage("Please log in to add comments.", false);
                        return;
                    }

                    int userId = Convert.ToInt32(Session["userId"]);
                    string content = txtNewComment.Text.Trim();

                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        conn.Open();
                        using (SqlTransaction transaction = conn.BeginTransaction())
                        {
                            try
                            {
                                // Insert comment
                                string insertQuery = @"
                                    INSERT INTO ForumComments (PostID, UserID, Content, CommentDate, IsActive)
                                    VALUES (@PostID, @UserID, @Content, GETDATE(), 1)";

                                using (SqlCommand cmd = new SqlCommand(insertQuery, conn, transaction))
                                {
                                    cmd.Parameters.AddWithValue("@PostID", currentPostId);
                                    cmd.Parameters.AddWithValue("@UserID", userId);
                                    cmd.Parameters.AddWithValue("@Content", content);
                                    cmd.ExecuteNonQuery();
                                }

                                // Update comment count
                                string updateQuery = "UPDATE ForumPosts SET Comments = Comments + 1 WHERE PostID = @PostID";
                                using (SqlCommand updateCmd = new SqlCommand(updateQuery, conn, transaction))
                                {
                                    updateCmd.Parameters.AddWithValue("@PostID", currentPostId);
                                    updateCmd.ExecuteNonQuery();
                                }

                                transaction.Commit();

                                txtNewComment.Text = "";
                                LoadComments();
                                LoadPostDetails(); // Refresh comment count
                                ShowMessage("Comment added successfully!", true);
                            }
                            catch (Exception)
                            {
                                transaction.Rollback();
                                throw;
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    ShowMessage("Error adding comment: " + ex.Message, false);
                }
            }
        }

        protected void rptComments_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int commentId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "Delete")
            {
                DeleteComment(commentId);
            }
            else if (e.CommandName == "Edit")
            {
                // Toggle edit mode for comment
                ScriptManager.RegisterStartupScript(this, GetType(), "toggleEdit",
                    $"toggleEdit({commentId});", true);
            }
            else if (e.CommandName == "SaveEdit")
            {
                SaveCommentEdit(commentId, e.Item);
            }
            else if (e.CommandName == "CancelEdit")
            {
                // Toggle back to view mode
                ScriptManager.RegisterStartupScript(this, GetType(), "cancelEdit",
                    $"toggleEdit({commentId});", true);
            }
        }

        private void DeleteComment(int commentId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    using (SqlTransaction transaction = conn.BeginTransaction())
                    {
                        try
                        {
                            // Soft delete comment
                            string deleteQuery = "UPDATE ForumComments SET IsActive = 0 WHERE CommentID = @CommentID";
                            using (SqlCommand cmd = new SqlCommand(deleteQuery, conn, transaction))
                            {
                                cmd.Parameters.AddWithValue("@CommentID", commentId);
                                cmd.ExecuteNonQuery();
                            }

                            // Update comment count
                            string updateQuery = "UPDATE ForumPosts SET Comments = Comments - 1 WHERE PostID = @PostID AND Comments > 0";
                            using (SqlCommand updateCmd = new SqlCommand(updateQuery, conn, transaction))
                            {
                                updateCmd.Parameters.AddWithValue("@PostID", currentPostId);
                                updateCmd.ExecuteNonQuery();
                            }

                            transaction.Commit();

                            // Refresh all displays after comment deletion
                            LoadComments();
                            LoadPostDetails(); // Refresh comment count and post images
                            LoadImageManagement(); // Ensure image management stays refreshed

                            ShowMessage("Comment deleted successfully!", true);
                        }
                        catch (Exception)
                        {
                            transaction.Rollback();
                            throw;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting comment: " + ex.Message, false);
            }
        }

        private void SaveCommentEdit(int commentId, RepeaterItem item)
        {
            try
            {
                TextBox txtEditComment = (TextBox)item.FindControl("txtEditComment");
                if (txtEditComment != null)
                {
                    string newContent = txtEditComment.Text.Trim();

                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        string query = "UPDATE ForumComments SET Content = @Content WHERE CommentID = @CommentID";
                        using (SqlCommand cmd = new SqlCommand(query, conn))
                        {
                            cmd.Parameters.AddWithValue("@Content", newContent);
                            cmd.Parameters.AddWithValue("@CommentID", commentId);

                            conn.Open();
                            cmd.ExecuteNonQuery();
                        }
                    }

                    // Refresh all displays after comment edit
                    LoadComments();
                    LoadPostDetails(); // This will reload post images
                    LoadImageManagement(); // This will reload image management section

                    ShowMessage("Comment updated successfully!", true);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error updating comment: " + ex.Message, false);
            }
        }

        protected void lnkBack_Click(object sender, EventArgs e)
        {
            string userType = Session["userType"]?.ToString();

            // Redirect based on user type
            if (userType == "Admin")
            {
                Response.Redirect("Admin - Forum.aspx");
            }
            else if (userType == "Lecturer")
            {
                Response.Redirect("Lecture - Forum.aspx");
            }
            else if (userType == "Student")
            {
                Response.Redirect("Student - Forum.aspx");
            }
            else
            {
                // Default fallback
                Response.Redirect("Student - Forum.aspx");
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;

            if (isSuccess)
            {
                pnlMessage.CssClass = "alert alert-success";
            }
            else
            {
                pnlMessage.CssClass = "alert alert-danger";
            }

            // Auto-hide message after 5 seconds
            string script = @"
                <script type='text/javascript'>
                    setTimeout(function() {
                        var panel = document.getElementById('" + pnlMessage.ClientID + @"');
                        if (panel) {
                            panel.style.display = 'none';
                        }
                    }, 5000);
                </script>";
            ClientScript.RegisterStartupScript(this.GetType(), "autoHideMessage", script);
        }

        #region Helper Methods

        protected string GetCommentAuthorAvatar(object profilePicture, string username)
        {
            try
            {
                if (profilePicture != DBNull.Value && !string.IsNullOrEmpty(profilePicture.ToString()))
                {
                    string profilePicPath = profilePicture.ToString();
                    string fullPath = Server.MapPath(profilePicPath);

                    if (File.Exists(fullPath))
                    {
                        return $"<img src='{ResolveUrl(profilePicPath)}' alt='{HttpUtility.HtmlEncode(username)}' />";
                    }
                }

                // Return default avatar icon
                return "<i class='fas fa-user'></i>";
            }
            catch
            {
                return "<i class='fas fa-user'></i>";
            }
        }

        protected string GetImageThumbnail(object imagePath, string imageName)
        {
            try
            {
                if (imagePath != DBNull.Value && !string.IsNullOrEmpty(imagePath.ToString()))
                {
                    string imgPath = imagePath.ToString();
                    string fullPath = Server.MapPath(imgPath);

                    if (File.Exists(fullPath))
                    {
                        return $@"
                            <div class='image-thumbnail' style='display: inline-block; margin: 5px; text-align: center; border: 1px solid #ddd; border-radius: 8px; padding: 10px; background: white;'>
                                <img src='{ResolveUrl(imgPath)}' alt='{HttpUtility.HtmlEncode(imageName)}' 
                                     style='max-width: 100px; max-height: 100px; object-fit: cover; border-radius: 4px; display: block; margin-bottom: 5px; cursor: pointer;'
                                     onclick='openImageModal(""{ResolveUrl(imgPath)}"")' />
                                <div style='font-size: 12px; word-break: break-word; max-width: 100px;'>{HttpUtility.HtmlEncode(imageName)}</div>
                            </div>";
                    }
                }

                return $@"
                    <div class='image-thumbnail' style='display: inline-block; margin: 5px; text-align: center; border: 1px solid #ddd; border-radius: 8px; padding: 10px; background: #f9f9f9;'>
                        <div style='width: 100px; height: 100px; display: flex; align-items: center; justify-content: center; color: #999;'>
                            <i class='fas fa-image' style='font-size: 24px;'></i>
                        </div>
                        <div style='font-size: 12px; word-break: break-word; max-width: 100px; color: #999;'>File not found</div>
                    </div>";
            }
            catch
            {
                return "<div class='image-error'>Error loading image</div>";
            }
        }

        private bool ValidateImageFile(HttpPostedFile file)
        {
            // Check file size (2MB max)
            if (file.ContentLength > 2 * 1024 * 1024)
            {
                return false;
            }

            // Check file extension
            string extension = Path.GetExtension(file.FileName).ToLower();
            string[] allowedExtensions = { ".jpg", ".jpeg", ".png", ".gif", ".bmp" };

            if (!allowedExtensions.Contains(extension))
            {
                return false;
            }

            // Check MIME type
            string[] allowedMimeTypes = { "image/jpeg", "image/jpg", "image/png", "image/gif", "image/bmp" };
            if (!allowedMimeTypes.Contains(file.ContentType.ToLower()))
            {
                return false;
            }

            return true;
        }
        protected void btnRefresh_Click(object sender, EventArgs e)
{
    try
    {
        // Refresh all data on the page
        LoadPostDetails();
        LoadComments();
        LoadImageManagement();
        
        ShowMessage("Page refreshed successfully! ✨", true);
    }
    catch (Exception ex)
    {
        ShowMessage("Error refreshing page: " + ex.Message, false);
    }
}
        private string GenerateUniqueFileName(string originalFileName)
        {
            string extension = Path.GetExtension(originalFileName);
            string fileName = Path.GetFileNameWithoutExtension(originalFileName);

            // Create unique filename with timestamp
            string uniqueFileName = $"{fileName}_{DateTime.Now:yyyyMMddHHmmss}_{Guid.NewGuid().ToString("N").Substring(0, 8)}{extension}";

            return uniqueFileName;
        }

        #endregion
    }
}