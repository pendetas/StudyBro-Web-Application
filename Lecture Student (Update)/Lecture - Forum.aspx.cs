using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Data;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;

namespace Lecture_Student_Update
{
    public partial class Lecture___Forum : System.Web.UI.Page
    {
        // Connection string for database access
        string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
        private int pageSize = 10; // Number of posts per page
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
                // Load user data and forum posts
                LoadUserData();
                LoadForumPosts();
            }
        }

        private void LoadUserData()
        {
            string username = Session["username"].ToString();
            // Display the username on the forum
            lblUserName.Text = username;

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("SELECT * FROM UserTable WHERE username = @Username", conn);
                    cmd.Parameters.AddWithValue("@Username", username);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        // Update label with username (existing code)
                        if (!string.IsNullOrEmpty(reader["username"].ToString()))
                        {
                            lblUserName.Text = reader["username"].ToString();
                        }

                        // Store user ID for forum operations (existing code)
                        if (Session["userId"] == null && reader["UserId"] != DBNull.Value)
                        {
                            Session["userId"] = reader["UserId"].ToString();
                        }

                        // NEW: Load profile picture using same method as Student Forum
                        string profilePicture = "";
                        if (reader["profilePicture"] != DBNull.Value)
                        {
                            profilePicture = reader["profilePicture"].ToString();
                        }
                        SetProfilePicture(profilePicture);
                    }
                }
            }
            catch (Exception ex)
            {
                // Silently handle any errors loading user data
                System.Diagnostics.Debug.WriteLine("Error loading user data: " + ex.Message);

                // On error, ensure default image is set
                SetProfilePicture("");
            }
        }

        /// <summary>
        /// Sets the profile picture or shows default icon - Same method as Student Forum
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
                    // Check if file exists
                    string fullPath = Server.MapPath(profilePicturePath);
                    if (File.Exists(fullPath))
                    {
                        // User has a profile picture - show image, hide default icon
                        imgProfilePic.ImageUrl = ResolveUrl(profilePicturePath);
                        imgProfilePic.Visible = true;

                        // Add CSS class to profile container to hide default icon
                        profileImageContainer.Attributes["class"] = "profile-image has-image";

                        System.Diagnostics.Debug.WriteLine("Profile picture set: " + profilePicturePath);
                    }
                    else
                    {
                        // File doesn't exist - use default icon
                        imgProfilePic.Visible = false;
                        imgProfilePic.ImageUrl = "";
                        profileImageContainer.Attributes["class"] = "profile-image";
                    }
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

        #region Forum Posts Loading and Pagination

        private void LoadForumPosts(string searchTerm = "", string category = "")
        {
            try
            {
                int currentPage = GetCurrentPage();
                int offset = (currentPage - 1) * pageSize;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Build dynamic query based on filters
                    string whereClause = "WHERE fp.IsActive = 1";
                    List<SqlParameter> parameters = new List<SqlParameter>();

                    if (!string.IsNullOrEmpty(searchTerm))
                    {
                        whereClause += " AND (fp.Title LIKE @SearchTerm OR fp.Content LIKE @SearchTerm)";
                        parameters.Add(new SqlParameter("@SearchTerm", "%" + searchTerm + "%"));
                    }

                    if (!string.IsNullOrEmpty(category) && category != "all")
                    {
                        whereClause += " AND fp.Category = @Category";
                        parameters.Add(new SqlParameter("@Category", category));
                    }

                    // Main query with pagination
                    string query = $@"
                        WITH PostsWithImages AS (
                            SELECT 
                                fp.PostID,
                                fp.UserID,
                                fp.Title,
                                fp.Content,
                                fp.Category,
                                fp.PostDate,
                                fp.Likes,
                                fp.Comments,
                                ut.Username,
                                COUNT(fpi.ImageID) as ImageCount
                            FROM ForumPosts fp
                            INNER JOIN UserTable ut ON fp.UserID = ut.UserId
                            LEFT JOIN ForumPostImages fpi ON fp.PostID = fpi.PostID AND fpi.IsActive = 1
                            {whereClause}
                            GROUP BY fp.PostID, fp.UserID, fp.Title, fp.Content, fp.Category, 
                                     fp.PostDate, fp.Likes, fp.Comments, ut.Username
                        )
                        SELECT *
                        FROM PostsWithImages
                        ORDER BY PostDate DESC
                        OFFSET @Offset ROWS
                        FETCH NEXT @PageSize ROWS ONLY";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        // Add pagination parameters
                        cmd.Parameters.AddWithValue("@Offset", offset);
                        cmd.Parameters.AddWithValue("@PageSize", pageSize);

                        // Add filter parameters
                        cmd.Parameters.AddRange(parameters.ToArray());

                        using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                        {
                            DataTable dt = new DataTable();
                            da.Fill(dt);

                            rptPosts.DataSource = dt;
                            rptPosts.DataBind();
                        }
                    }

                    // Load pagination
                    LoadPagination(searchTerm, category);
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Error loading forum posts: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Error loading forum posts: " + ex.Message);
            }
        }

        private void LoadPagination(string searchTerm = "", string category = "")
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Build count query with same filters
                    string whereClause = "WHERE fp.IsActive = 1";
                    List<SqlParameter> parameters = new List<SqlParameter>();

                    if (!string.IsNullOrEmpty(searchTerm))
                    {
                        whereClause += " AND (fp.Title LIKE @SearchTerm OR fp.Content LIKE @SearchTerm)";
                        parameters.Add(new SqlParameter("@SearchTerm", "%" + searchTerm + "%"));
                    }

                    if (!string.IsNullOrEmpty(category) && category != "all")
                    {
                        whereClause += " AND fp.Category = @Category";
                        parameters.Add(new SqlParameter("@Category", category));
                    }

                    string countQuery = $@"
                        SELECT COUNT(DISTINCT fp.PostID)
                        FROM ForumPosts fp
                        INNER JOIN UserTable ut ON fp.UserID = ut.UserId
                        {whereClause}";

                    using (SqlCommand cmd = new SqlCommand(countQuery, conn))
                    {
                        cmd.Parameters.AddRange(parameters.ToArray());

                        int totalPosts = Convert.ToInt32(cmd.ExecuteScalar());
                        int totalPages = (int)Math.Ceiling((double)totalPosts / pageSize);

                        // Create page numbers list
                        List<int> pageNumbers = new List<int>();
                        for (int i = 1; i <= totalPages; i++)
                        {
                            pageNumbers.Add(i);
                        }

                        rptPagination.DataSource = pageNumbers;
                        rptPagination.DataBind();

                        // Store current page in ViewState
                        if (ViewState["CurrentPage"] == null)
                        {
                            ViewState["CurrentPage"] = 1;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading pagination: " + ex.Message);
            }
        }

        private int GetCurrentPage()
        {
            if (ViewState["CurrentPage"] != null)
            {
                return Convert.ToInt32(ViewState["CurrentPage"]);
            }
            return 1;
        }

        #endregion

        #region Post Creation and Management

        protected void btnSavePost_Click(object sender, EventArgs e)
        {
            System.Diagnostics.Debug.WriteLine("Save Post button clicked!");

            if (!Page.IsValid)
            {
                System.Diagnostics.Debug.WriteLine("Page validation failed!");
                ShowAlert("Please fill in all required fields.", "error");
                return;
            }

            try
            {
                // Get user ID from session
                if (Session["userId"] == null)
                {
                    System.Diagnostics.Debug.WriteLine("No userId in session!");
                    ShowAlert("Session expired. Please login again.", "error");
                    return;
                }

                int userId = Convert.ToInt32(Session["userId"]);
                string title = txtPostTitle.Text.Trim();
                string content = txtPostContent.Text.Trim();
                string category = ddlCategory.SelectedValue;

                // Additional validation
                if (string.IsNullOrEmpty(title))
                {
                    ShowAlert("Post title is required.", "error");
                    return;
                }

                if (string.IsNullOrEmpty(content))
                {
                    ShowAlert("Post content is required.", "error");
                    return;
                }

                if (title.Length > 200)
                {
                    ShowAlert("Post title must be less than 200 characters.", "error");
                    return;
                }

                if (content.Length > 5000)
                {
                    ShowAlert("Post content must be less than 5000 characters.", "error");
                    return;
                }

                System.Diagnostics.Debug.WriteLine($"Creating post: Title={title}, Content={content}, Category={category}, UserId={userId}");

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();
                    using (SqlTransaction transaction = conn.BeginTransaction())
                    {
                        try
                        {
                            // Insert the forum post
                            string insertPostQuery = @"
                        INSERT INTO ForumPosts (UserID, Title, Content, Category, PostDate, Likes, Comments, IsActive)
                        VALUES (@UserID, @Title, @Content, @Category, GETDATE(), 0, 0, 1);
                        SELECT SCOPE_IDENTITY();";

                            int postId;
                            using (SqlCommand cmd = new SqlCommand(insertPostQuery, conn, transaction))
                            {
                                cmd.Parameters.AddWithValue("@UserID", userId);
                                cmd.Parameters.AddWithValue("@Title", title);
                                cmd.Parameters.AddWithValue("@Content", content);
                                cmd.Parameters.AddWithValue("@Category", category);

                                object result = cmd.ExecuteScalar();
                                if (result == null)
                                {
                                    throw new Exception("Failed to create post - no ID returned");
                                }
                                postId = Convert.ToInt32(result);
                                System.Diagnostics.Debug.WriteLine($"Post created with ID: {postId}");
                            }

                            // Handle image uploads
                            int imageCount = 0;
                            if (fuPostImage.HasFiles)
                            {
                                string uploadPath = Server.MapPath("~/Uploads/ForumImages/");

                                // Create directory if it doesn't exist
                                if (!Directory.Exists(uploadPath))
                                {
                                    Directory.CreateDirectory(uploadPath);
                                }

                                foreach (HttpPostedFile file in fuPostImage.PostedFiles)
                                {
                                    if (file != null && file.ContentLength > 0)
                                    {
                                        // Validate file
                                        if (ValidateImageFile(file))
                                        {
                                            string fileName = GenerateUniqueFileName(file.FileName);
                                            string filePath = Path.Combine(uploadPath, fileName);
                                            string relativePath = "~/Uploads/ForumImages/" + fileName;

                                            // Save file
                                            file.SaveAs(filePath);

                                            // Insert image record
                                            string insertImageQuery = @"
                                        INSERT INTO ForumPostImages (PostID, ImagePath, ImageName, ImageSize, UploadDate, IsActive)
                                        VALUES (@PostID, @ImagePath, @ImageName, @ImageSize, GETDATE(), 1)";

                                            using (SqlCommand imgCmd = new SqlCommand(insertImageQuery, conn, transaction))
                                            {
                                                imgCmd.Parameters.AddWithValue("@PostID", postId);
                                                imgCmd.Parameters.AddWithValue("@ImagePath", relativePath);
                                                imgCmd.Parameters.AddWithValue("@ImageName", file.FileName);
                                                imgCmd.Parameters.AddWithValue("@ImageSize", file.ContentLength);

                                                imgCmd.ExecuteNonQuery();
                                                imageCount++;
                                            }
                                        }
                                        else
                                        {
                                            ShowAlert($"Invalid image file: {file.FileName}. Only JPG, PNG, GIF, and BMP files under 2MB are allowed.", "error");
                                        }
                                    }
                                }
                            }

                            transaction.Commit();
                            System.Diagnostics.Debug.WriteLine("Transaction committed successfully");

                            // Clear form
                            ClearPostForm();

                            // Reload posts
                            LoadForumPosts();

                            // Show detailed success message
                            string successMessage = $"Post '{title}' has been published successfully!";
                            if (imageCount > 0)
                            {
                                successMessage += $" {imageCount} image(s) were uploaded.";
                            }

                            ShowAlert(successMessage, "success");

                            // Close modal via JavaScript
                            string closeModalScript = @"
                        <script type='text/javascript'>
                            document.addEventListener('DOMContentLoaded', function() {
                                setTimeout(function() {
                                    closePostModal();
                                }, 1500); // Close modal after 1.5 seconds
                            });
                        </script>";

                            ClientScript.RegisterStartupScript(this.GetType(), "closeModal", closeModalScript);

                            System.Diagnostics.Debug.WriteLine("Post creation completed successfully");
                        }
                        catch (Exception ex)
                        {
                            transaction.Rollback();
                            System.Diagnostics.Debug.WriteLine($"Transaction rolled back due to error: {ex.Message}");
                            throw ex;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error creating post: {ex.Message}");
                ShowAlert("Error creating post: " + ex.Message, "error");
            }
        }

        protected void btnConfirmDelete_Click(object sender, EventArgs e)
        {
            try
            {
                int postId = Convert.ToInt32(hdnDeletePostID.Value);

                if (Session["userId"] == null)
                {
                    ShowAlert("Session expired. Please login again.", "error");
                    return;
                }

                int currentUserId = Convert.ToInt32(Session["userId"]);

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Verify user owns this post or is admin
                    string checkOwnerQuery = "SELECT UserID FROM ForumPosts WHERE PostID = @PostID";
                    using (SqlCommand checkCmd = new SqlCommand(checkOwnerQuery, conn))
                    {
                        checkCmd.Parameters.AddWithValue("@PostID", postId);
                        object result = checkCmd.ExecuteScalar();

                        if (result == null)
                        {
                            ShowAlert("Post not found.", "error");
                            return;
                        }

                        int postOwnerUserId = Convert.ToInt32(result);

                        // Allow deletion if user owns the post or is admin
                        if (postOwnerUserId != currentUserId && Session["userType"]?.ToString() != "Admin")
                        {
                            ShowAlert("You can only delete your own posts.", "error");
                            return;
                        }
                    }

                    using (SqlTransaction transaction = conn.BeginTransaction())
                    {
                        try
                        {
                            // Soft delete related images
                            string deleteImagesQuery = "UPDATE ForumPostImages SET IsActive = 0 WHERE PostID = @PostID";
                            using (SqlCommand cmd = new SqlCommand(deleteImagesQuery, conn, transaction))
                            {
                                cmd.Parameters.AddWithValue("@PostID", postId);
                                cmd.ExecuteNonQuery();
                            }

                            // Soft delete related comments
                            string deleteCommentsQuery = "UPDATE ForumComments SET IsActive = 0 WHERE PostID = @PostID";
                            using (SqlCommand cmd = new SqlCommand(deleteCommentsQuery, conn, transaction))
                            {
                                cmd.Parameters.AddWithValue("@PostID", postId);
                                cmd.ExecuteNonQuery();
                            }

                            // Soft delete the post
                            string deletePostQuery = "UPDATE ForumPosts SET IsActive = 0 WHERE PostID = @PostID";
                            using (SqlCommand cmd = new SqlCommand(deletePostQuery, conn, transaction))
                            {
                                cmd.Parameters.AddWithValue("@PostID", postId);
                                cmd.ExecuteNonQuery();
                            }

                            transaction.Commit();

                            // Reload posts
                            LoadForumPosts();

                            ShowAlert("Post deleted successfully!", "success");
                        }
                        catch (Exception ex)
                        {
                            transaction.Rollback();
                            throw ex;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Error deleting post: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Error deleting post: " + ex.Message);
            }
        }

        #endregion

        #region Search and Filtering

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string searchTerm = txtSearch.Text.Trim();
            ViewState["CurrentPage"] = 1; // Reset to first page
            LoadForumPosts(searchTerm);
        }

        #endregion

        #region Event Handlers

        protected void rptPosts_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "Delete")
            {
                // This will be handled by client-side JavaScript
                // The actual deletion is handled by btnConfirmDelete_Click
            }
            else if (e.CommandName == "ViewDetails")
            {
                int postId = Convert.ToInt32(e.CommandArgument);
                Response.Redirect($"ForumPostDetails.aspx?postId={postId}");
            }
        }

        protected void rptPosts_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType == ListItemType.Item || e.Item.ItemType == ListItemType.AlternatingItem)
            {
                DataRowView drv = (DataRowView)e.Item.DataItem;
                int postId = Convert.ToInt32(drv["PostID"]);
                int imageCount = Convert.ToInt32(drv["ImageCount"]);
                string postUsername = drv["Username"].ToString(); // Get the post author's username

                // Load poster's profile picture using same method as sidebar
                Image imgPosterAvatar = (Image)e.Item.FindControl("imgPosterAvatar");
                HtmlGenericControl posterAvatarContainer = (HtmlGenericControl)e.Item.FindControl("posterAvatarContainer");
                if (imgPosterAvatar != null && posterAvatarContainer != null)
                {
                    LoadPosterProfilePicture(imgPosterAvatar, posterAvatarContainer, postUsername);
                }

                if (Session["userId"] != null)
                {
                    int currentUserId = Convert.ToInt32(Session["userId"]);
                    int postUserId = Convert.ToInt32(drv["UserID"]);

                    // Show/hide delete button based on ownership
                    LinkButton lnkDelete = (LinkButton)e.Item.FindControl("lnkDelete");
                    if (lnkDelete != null)
                    {
                        // Only show delete button for post owner or admin
                        bool canDelete = (postUserId == currentUserId) ||
                                       (Session["userType"]?.ToString() == "Admin");
                        lnkDelete.Visible = canDelete;

                        if (canDelete)
                        {
                            lnkDelete.Attributes["data-postid"] = postId.ToString();
                        }
                    }
                }

                // Load images if any exist
                if (imageCount > 0)
                {
                    HtmlGenericControl postImagesDiv = (HtmlGenericControl)e.Item.FindControl("postImages");
                    if (postImagesDiv != null)
                    {
                        LoadPostImages(postId, postImagesDiv);
                    }
                }
            }
        }

        /// <summary>
        /// Sets the profile picture for forum post avatars using same method as sidebar
        /// </summary>
        /// <param name="imgControl">Image control to set</param>
        /// <param name="containerControl">Container control for CSS classes</param>
        /// <param name="username">Username of the post author</param>
        private void LoadPosterProfilePicture(Image imgControl, HtmlGenericControl containerControl, string username)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT profilePicture FROM UserTable WHERE username = @Username";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@Username", username);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        string profilePicturePath = "";
                        if (reader["profilePicture"] != DBNull.Value)
                        {
                            profilePicturePath = reader["profilePicture"].ToString();
                        }

                        // Use same logic as sidebar profile picture
                        bool hasProfilePicture = !string.IsNullOrEmpty(profilePicturePath) &&
                                               !profilePicturePath.Contains("placeholder") &&
                                               profilePicturePath.Trim() != "" &&
                                               !profilePicturePath.Contains("via.placeholder.com");

                        if (hasProfilePicture)
                        {
                            // Check if file exists
                            string fullPath = Server.MapPath(profilePicturePath);
                            if (File.Exists(fullPath))
                            {
                                // User has a profile picture - show image, hide default icon
                                imgControl.ImageUrl = ResolveUrl(profilePicturePath);
                                imgControl.Visible = true;

                                // Add CSS class to container to hide default icon
                                containerControl.Attributes["class"] = "poster-avatar has-image";
                            }
                            else
                            {
                                // File doesn't exist - use default icon
                                imgControl.Visible = false;
                                imgControl.ImageUrl = "";
                                containerControl.Attributes["class"] = "poster-avatar";
                            }
                        }
                        else
                        {
                            // No profile picture - show default icon, hide image
                            imgControl.Visible = false;
                            imgControl.ImageUrl = "";
                            containerControl.Attributes["class"] = "poster-avatar";
                        }
                    }
                    else
                    {
                        // User not found - use default
                        imgControl.Visible = false;
                        imgControl.ImageUrl = "";
                        containerControl.Attributes["class"] = "poster-avatar";
                    }
                }
            }
            catch (Exception ex)
            {
                // On error, use default
                imgControl.Visible = false;
                imgControl.ImageUrl = "";
                containerControl.Attributes["class"] = "poster-avatar";
                System.Diagnostics.Debug.WriteLine("Error loading poster profile picture: " + ex.Message);
            }
        }

        protected void rptPagination_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "Page")
            {
                ViewState["CurrentPage"] = Convert.ToInt32(e.CommandArgument);
                string searchTerm = txtSearch.Text.Trim();
                LoadForumPosts(searchTerm);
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

        #endregion

        #region Helper Methods

        private void ShowAlert(string message, string type)
        {
            string script = $@"
                <script type='text/javascript'>
                    document.addEventListener('DOMContentLoaded', function() {{
                        showNotification('{HttpUtility.JavaScriptStringEncode(message)}', '{type}');
                    }});
                </script>";

            ClientScript.RegisterStartupScript(this.GetType(), "notification", script);
        }

        private void LoadPostImages(int postId, HtmlGenericControl container)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string query = @"
                        SELECT ImagePath, ImageName
                        FROM ForumPostImages
                        WHERE PostID = @PostID AND IsActive = 1
                        ORDER BY UploadDate";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@PostID", postId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                string imagePath = reader["ImagePath"].ToString();
                                string imageName = reader["ImageName"].ToString();

                                // Create image element
                                HtmlGenericControl img = new HtmlGenericControl("img");
                                img.Attributes["src"] = ResolveUrl(imagePath);
                                img.Attributes["alt"] = imageName;
                                img.Attributes["onclick"] = $"openImageModal('{ResolveUrl(imagePath)}')";
                                img.Attributes["style"] = "max-width: 150px; max-height: 150px; margin-right: 10px; margin-bottom: 10px; border-radius: 8px; cursor: pointer; object-fit: cover;";

                                container.Controls.Add(img);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                // Log error but don't break the page
                System.Diagnostics.Debug.WriteLine("Error loading post images: " + ex.Message);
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

        private string GenerateUniqueFileName(string originalFileName)
        {
            string extension = Path.GetExtension(originalFileName);
            string fileName = Path.GetFileNameWithoutExtension(originalFileName);

            // Create unique filename with timestamp
            string uniqueFileName = $"{fileName}{DateTime.Now:yyyyMMddHHmmss}{Guid.NewGuid().ToString("N").Substring(0, 8)}{extension}";

            return uniqueFileName;
        }

        private void ClearPostForm()
        {
            txtPostTitle.Text = "";
            txtPostContent.Text = "";
            ddlCategory.SelectedIndex = 0;
            // File upload control will be cleared by client-side JavaScript
        }

        #endregion
    }
}