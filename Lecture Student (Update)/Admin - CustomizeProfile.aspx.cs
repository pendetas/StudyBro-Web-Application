using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;

namespace Lecture_Student_Update
{
    public partial class Admin___CustomizeProfile : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in and is an admin
            if (Session["UserID"] == null || Session["UserType"] == null)
            {
                Response.Redirect("Admin - Login.aspx");
                return;
            }

            string userType = Session["UserType"].ToString().ToLower();
            if (userType != "admin")
            {
                // Redirect non-admin users to login
                Response.Redirect("Admin - Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadCurrentProfileData();
                LoadSidebarProfile(); // Load sidebar profile information
            }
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
                string currentUserId = Session["UserID"]?.ToString();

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

                                    // Update the sidebar username label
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
                // Log error or use default display
                if (lblAdminName != null)
                {
                    lblAdminName.Text = "Admin User";
                }

                // Ensure default icon is visible if there's an error
                HtmlGenericControl defaultIconDiv = FindControlRecursive(this, "defaultIconDiv") as HtmlGenericControl;
                if (defaultIconDiv != null)
                {
                    defaultIconDiv.Visible = true;
                }

                Image imgSidebarAvatar = FindControlRecursive(this, "imgSidebarAvatar") as Image;
                if (imgSidebarAvatar != null)
                {
                    imgSidebarAvatar.Visible = false;
                }

                System.Diagnostics.Debug.WriteLine("Load sidebar profile error: " + ex.ToString());
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                SaveProfileChanges();
            }
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            // Reset form to original values
            LoadCurrentProfileData();
            LoadSidebarProfile(); // Refresh sidebar after canceling
            ShowMessage("Changes cancelled. Form reset to original values.", "info");
        }

        protected void btnUploadPicture_Click(object sender, EventArgs e)
        {
            if (fileProfilePicture.HasFile)
            {
                try
                {
                    // Check file size (2MB max)
                    if (fileProfilePicture.PostedFile.ContentLength > 2 * 1024 * 1024)
                    {
                        ShowMessage("File is too large. Maximum size is 2MB.", "error");
                        return;
                    }

                    // Check file type
                    string fileExt = Path.GetExtension(fileProfilePicture.FileName).ToLower();
                    if (fileExt != ".jpg" && fileExt != ".jpeg" && fileExt != ".png")
                    {
                        ShowMessage("Only JPG and PNG files are allowed.", "error");
                        return;
                    }

                    // Create uploads directory if it doesn't exist
                    string uploadFolder = Server.MapPath("~/uploads/profiles/");
                    if (!Directory.Exists(uploadFolder))
                    {
                        Directory.CreateDirectory(uploadFolder);
                    }

                    // Get username from session
                    string username = Session["Username"].ToString();

                    // Delete old profile picture if exists
                    DeleteOldProfilePicture();

                    // Generate unique filename using username and admin prefix
                    string fileName = "admin_profile_" + username + "_" + Guid.NewGuid().ToString() + fileExt;
                    string filePath = Path.Combine(uploadFolder, fileName);

                    // Save the file
                    fileProfilePicture.SaveAs(filePath);

                    // Update database with profile picture path
                    string relativePath = "~/uploads/profiles/" + fileName;
                    int userId = Convert.ToInt32(Session["UserID"]);

                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        SqlCommand cmd = new SqlCommand("UPDATE [dbo].[UserTable] SET [ProfilePicture] = @ProfilePicture WHERE [UserId] = @UserId", conn);
                        cmd.Parameters.AddWithValue("@ProfilePicture", relativePath);
                        cmd.Parameters.AddWithValue("@UserId", userId);

                        conn.Open();
                        int result = cmd.ExecuteNonQuery();

                        if (result > 0)
                        {
                            // Update image on page
                            imgProfile.ImageUrl = relativePath;

                            // Refresh sidebar profile to show new image
                            LoadSidebarProfile();

                            ShowMessage("Profile picture updated successfully!", "success");
                        }
                        else
                        {
                            ShowMessage("Failed to update profile picture.", "error");
                        }
                    }
                }
                catch (Exception ex)
                {
                    ShowMessage("Error uploading profile picture: " + ex.Message, "error");
                    System.Diagnostics.Debug.WriteLine("Upload error: " + ex.ToString());
                }
            }
            else
            {
                ShowMessage("Please select a file to upload.", "error");
            }
        }

        protected void btnDeleteProfilePic_Click(object sender, EventArgs e)
        {
            try
            {
                // Delete the actual file first
                DeleteOldProfilePicture();

                int userId = Convert.ToInt32(Session["UserID"]);

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "UPDATE [dbo].[UserTable] SET [ProfilePicture] = NULL WHERE [UserId] = @UserId";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@UserId", userId);

                    conn.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        imgProfile.ImageUrl = "https://via.placeholder.com/150x150/4ecdc4/ffffff?text=Admin";

                        // Refresh sidebar profile to show default icon
                        LoadSidebarProfile();

                        ShowMessage("Profile picture deleted successfully!", "success");
                    }
                    else
                    {
                        ShowMessage("Failed to delete profile picture.", "error");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting profile picture: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Delete profile picture error: " + ex.ToString());
            }
        }

        private void LoadCurrentProfileData()
        {
            try
            {
                int userId = Convert.ToInt32(Session["UserID"]);

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();

                    string query = @"SELECT [FullName], [Username], [Email], [UserType], [ProfilePicture] 
                                   FROM [dbo].[UserTable] 
                                   WHERE [UserId] = @UserId";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // Display current profile info
                                string fullName = reader["FullName"].ToString();
                                string username = reader["Username"].ToString();
                                string email = reader["Email"].ToString();
                                string userType = reader["UserType"].ToString();
                                string profilePicture = reader["ProfilePicture"].ToString();

                                lblCurrentName.Text = fullName;
                                lblCurrentUsername.Text = username;
                                lblCurrentEmail.Text = email;
                                lblCurrentRole.Text = userType;

                                // Update sidebar name if control exists
                                if (lblAdminName != null)
                                {
                                    lblAdminName.Text = string.IsNullOrEmpty(fullName) ? username : fullName;
                                }

                                // Set profile picture
                                if (!string.IsNullOrEmpty(profilePicture))
                                {
                                    imgProfile.ImageUrl = profilePicture;
                                }
                                else
                                {
                                    imgProfile.ImageUrl = "https://via.placeholder.com/150x150/4ecdc4/ffffff?text=Admin";
                                }

                                // Populate form fields - CORRECTED to use txtFullName
                                txtFullName.Text = fullName;
                                txtUsername.Text = username;

                                // Clear password fields
                                txtNewPassword.Text = "";
                                txtConfirmPassword.Text = "";
                            }
                            else
                            {
                                ShowMessage("Profile data not found. Please try again.", "error");
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading profile data: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Load profile error: " + ex.ToString());
            }
        }

        private void SaveProfileChanges()
        {
            try
            {
                int userId = Convert.ToInt32(Session["UserID"]);
                string fullName = txtFullName.Text.Trim(); // CORRECTED: Use txtFullName instead of first/last name
                string username = txtUsername.Text.Trim();
                string newPassword = txtNewPassword.Text;

                // Validate inputs
                if (string.IsNullOrEmpty(fullName))
                {
                    ShowMessage("Full name is required.", "error");
                    return;
                }

                if (string.IsNullOrEmpty(username))
                {
                    ShowMessage("Username is required.", "error");
                    return;
                }

                // Check if username is already taken by another user
                if (!IsUsernameAvailable(username, userId))
                {
                    ShowMessage("Username is already taken by another user. Please choose a different username.", "error");
                    return;
                }

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();

                    string query;
                    SqlCommand cmd;

                    // Check if password should be updated
                    if (!string.IsNullOrEmpty(newPassword))
                    {
                        // Validate password length
                        if (newPassword.Length < 6)
                        {
                            ShowMessage("Password must be at least 6 characters long.", "error");
                            return;
                        }

                        // Encode the new password using Base64
                        string encodedPassword = EncodePasswordBase64(newPassword);

                        // Update profile with new password (Base64 encoded)
                        query = @"UPDATE [dbo].[UserTable] 
                                SET [FullName] = @FullName, 
                                    [Username] = @Username, 
                                    [Password] = @Password 
                                WHERE [UserId] = @UserId";

                        cmd = new SqlCommand(query, con);
                        cmd.Parameters.AddWithValue("@FullName", fullName);
                        cmd.Parameters.AddWithValue("@Username", username);
                        cmd.Parameters.AddWithValue("@Password", encodedPassword); // Store Base64 encoded password
                        cmd.Parameters.AddWithValue("@UserId", userId);
                    }
                    else
                    {
                        // Update profile without changing password
                        query = @"UPDATE [dbo].[UserTable] 
                                SET [FullName] = @FullName, 
                                    [Username] = @Username 
                                WHERE [UserId] = @UserId";

                        cmd = new SqlCommand(query, con);
                        cmd.Parameters.AddWithValue("@FullName", fullName);
                        cmd.Parameters.AddWithValue("@Username", username);
                        cmd.Parameters.AddWithValue("@UserId", userId);
                    }

                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        // Update session variables with new data
                        Session["FullName"] = fullName;
                        Session["Username"] = username;

                        // Clear password fields
                        txtNewPassword.Text = "";
                        txtConfirmPassword.Text = "";

                        // Reload the current profile display
                        LoadCurrentProfileData();

                        // Refresh sidebar profile to show updated name
                        LoadSidebarProfile();

                        string message = !string.IsNullOrEmpty(newPassword)
                            ? "Profile updated successfully! Your password has also been changed."
                            : "Profile updated successfully!";

                        ShowMessage(message, "success");
                    }
                    else
                    {
                        ShowMessage("Failed to update profile. Please try again.", "error");
                    }
                }
            }
            catch (SqlException ex)
            {
                string errorMessage = "Database error: ";

                switch (ex.Number)
                {
                    case 2627: // Unique constraint violation
                        errorMessage += "Username is already taken. Please choose a different username.";
                        break;
                    case 547: // Check constraint violation
                        errorMessage += "Invalid data provided. Please check your inputs.";
                        break;
                    default:
                        errorMessage += "Please try again later.";
                        break;
                }

                ShowMessage(errorMessage, "error");
                System.Diagnostics.Debug.WriteLine("SQL Error: " + ex.ToString());
            }
            catch (Exception ex)
            {
                ShowMessage("An unexpected error occurred. Please try again.", "error");
                System.Diagnostics.Debug.WriteLine("Save profile error: " + ex.ToString());
            }
        }

        /// <summary>
        /// Encodes a password using Base64 encoding only (same as registration system)
        /// </summary>
        /// <param name="password">The plain text password to encode</param>
        /// <returns>Base64 encoded password</returns>
        private string EncodePasswordBase64(string password)
        {
            // Convert the password string to UTF8 bytes
            byte[] passwordBytes = Encoding.UTF8.GetBytes(password);

            // Convert the byte array to Base64 string
            return Convert.ToBase64String(passwordBytes);
        }

        /// <summary>
        /// Decodes a Base64 encoded password back to plain text
        /// </summary>
        /// <param name="encodedPassword">The Base64 encoded password</param>
        /// <returns>Decoded plain text password</returns>
        private string DecodePasswordBase64(string encodedPassword)
        {
            try
            {
                // Convert Base64 string back to bytes
                byte[] passwordBytes = Convert.FromBase64String(encodedPassword);

                // Convert bytes back to UTF8 string
                return Encoding.UTF8.GetString(passwordBytes);
            }
            catch (Exception)
            {
                // If decoding fails, return empty string
                return string.Empty;
            }
        }

        /// <summary>
        /// Verifies a password against a stored Base64 encoded password
        /// </summary>
        /// <param name="password">The plain text password to verify</param>
        /// <param name="storedEncodedPassword">The stored Base64 encoded password</param>
        /// <returns>True if password matches, false otherwise</returns>
        private bool VerifyPasswordBase64(string password, string storedEncodedPassword)
        {
            try
            {
                // Decode the stored password
                string decodedStoredPassword = DecodePasswordBase64(storedEncodedPassword);

                // Compare the plain text passwords
                return string.Equals(password, decodedStoredPassword, StringComparison.Ordinal);
            }
            catch (Exception)
            {
                // If verification fails, return false
                return false;
            }
        }

        /// <summary>
        /// Validates that a string is a proper Base64 encoding (but NOT a SHA256 hash)
        /// </summary>
        /// <param name="encodedPassword">The encoded password to validate</param>
        /// <returns>True if valid Base64 encoding format, false otherwise</returns>
        private bool IsValidBase64Encoding(string encodedPassword)
        {
            try
            {
                // Reject empty or null strings
                if (string.IsNullOrEmpty(encodedPassword))
                    return false;

                // Reject strings that look like SHA256 hashes (exactly 44 characters)
                // This ensures we reject old SHA256+Base64 passwords
                if (encodedPassword.Length == 44)
                    return false;

                // Check if it's valid Base64 by trying to decode it
                byte[] data = Convert.FromBase64String(encodedPassword);

                // Must have some data
                if (data.Length == 0)
                    return false;

                // Try to convert back to string to ensure it's valid UTF8
                string decodedString = Encoding.UTF8.GetString(data);

                // Just check if we got a non-empty string back
                return !string.IsNullOrEmpty(decodedString);
            }
            catch (Exception)
            {
                // If Base64 decoding fails, it's not a valid Base64 encoding
                return false;
            }
        }

        private bool IsUsernameAvailable(string username, int currentUserId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();

                    string query = @"SELECT COUNT(*) FROM [dbo].[UserTable] 
                                   WHERE [Username] = @Username AND [UserId] != @UserId";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@Username", username);
                        cmd.Parameters.AddWithValue("@UserId", currentUserId);

                        int count = Convert.ToInt32(cmd.ExecuteScalar());
                        return count == 0; // Username is available if count is 0
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Username check error: " + ex.ToString());
                return false; // Assume not available if there's an error
            }
        }

        private void DeleteOldProfilePicture()
        {
            try
            {
                int userId = Convert.ToInt32(Session["UserID"]);

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT [ProfilePicture] FROM [dbo].[UserTable] WHERE [UserId] = @UserId";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@UserId", userId);

                    conn.Open();
                    object result = cmd.ExecuteScalar();

                    if (result != null && !string.IsNullOrEmpty(result.ToString()))
                    {
                        string oldPicturePath = Server.MapPath(result.ToString());
                        if (File.Exists(oldPicturePath))
                        {
                            File.Delete(oldPicturePath);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                // Log but don't show error to user - this is cleanup
                System.Diagnostics.Debug.WriteLine("Delete old picture error: " + ex.ToString());
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            try
            {
                // Clear all session variables
                Session.Clear();
                Session.Abandon();

                // Redirect to login page
                Response.Redirect("Admin - Login.aspx");
            }
            catch (Exception ex)
            {
                // Log the error if needed
                System.Diagnostics.Debug.WriteLine("Logout error: " + ex.ToString());

                // Still redirect to login page even if there's an error
                Response.Redirect("Admin - Login.aspx");
            }
        }

        private void ShowMessage(string message, string type)
        {
            litMessage.Text = "<div class='message " + type + "'>" + HttpUtility.HtmlEncode(message) + "</div>";
        }
    }
}