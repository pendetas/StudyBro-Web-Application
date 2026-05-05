using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;
using System.Text;
using System.Web.UI.HtmlControls;

namespace Lecture___Students
{
    public partial class Lecture___Profile : System.Web.UI.Page
    {
        // Get connection string from web.config
        string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["username"] == null)
            {
                Response.Redirect("Lecture - Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                // Load user data
                LoadUserProfile();
            }
        }

        private void LoadUserProfile()
        {
            string username = Session["username"].ToString();

            // Set username in sidebar immediately - no database reading for name
            lblSidebarUserName.Text = username;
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

                        // Load profile data for form
                        string fullName = reader["fullname"] != DBNull.Value ? reader["fullname"].ToString() : "";
                        string email = reader["email"] != DBNull.Value ? reader["email"].ToString() : "";
                        string userType = reader["userType"] != DBNull.Value ? reader["userType"].ToString() : "";

                        // Handle Date of Birth
                        string dateOfBirth = "";
                        if (reader["dateOfBirth"] != DBNull.Value)
                        {
                            DateTime dob = Convert.ToDateTime(reader["dateOfBirth"]);
                            dateOfBirth = dob.ToString("yyyy-MM-dd"); // Format for HTML5 date input
                        }

                        // Set form fields
                        txtFullName.Text = fullName;
                        txtEmail.Text = email;
                        txtUsername.Text = username;
                        txtUserType.Text = userType;
                        txtDateOfBirth.Text = dateOfBirth;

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
                ShowError("Error loading user data: " + ex.Message);
                System.Diagnostics.Debug.WriteLine("Error loading profile data: " + ex.Message);
                // Username is already set above, so no need to set it again
            }
        }

        /// <summary>
        /// Sets the profile picture or shows default icon for both sidebar and main profile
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
                    // User has a profile picture - show images, hide default icons
                    // Sidebar profile
                    imgSidebarProfile.ImageUrl = profilePicturePath;
                    imgSidebarProfile.Visible = true;
                    sidebarProfileImageContainer.Attributes["class"] = "profile-image has-image";

                    // Main profile
                    imgProfile.ImageUrl = profilePicturePath;
                    imgProfile.Visible = true;
                    mainProfileImageContainer.Attributes["class"] = "main-profile-container has-image";

                    System.Diagnostics.Debug.WriteLine("Profile picture set: " + profilePicturePath);
                }
                else
                {
                    // No profile picture - show default icons, hide images
                    // Sidebar profile
                    imgSidebarProfile.Visible = false;
                    imgSidebarProfile.ImageUrl = "";
                    sidebarProfileImageContainer.Attributes["class"] = "profile-image";

                    // Main profile
                    imgProfile.Visible = false;
                    imgProfile.ImageUrl = "";
                    mainProfileImageContainer.Attributes["class"] = "main-profile-container";

                    System.Diagnostics.Debug.WriteLine("Using default profile icon");
                }
            }
            catch (Exception ex)
            {
                // If there's any error, fall back to default icons
                imgSidebarProfile.Visible = false;
                imgSidebarProfile.ImageUrl = "";
                sidebarProfileImageContainer.Attributes["class"] = "profile-image";

                imgProfile.Visible = false;
                imgProfile.ImageUrl = "";
                mainProfileImageContainer.Attributes["class"] = "main-profile-container";

                System.Diagnostics.Debug.WriteLine("Error setting profile picture, using default: " + ex.Message);
            }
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
                        ShowError("File is too large. Maximum size is 2MB.");
                        return;
                    }

                    // Check file type
                    string fileExt = Path.GetExtension(fileProfilePicture.FileName).ToLower();
                    if (fileExt != ".jpg" && fileExt != ".jpeg" && fileExt != ".png")
                    {
                        ShowError("Only JPG and PNG files are allowed.");
                        return;
                    }

                    // Create uploads directory if it doesn't exist
                    string uploadFolder = Server.MapPath("~/uploads/profiles/");
                    if (!Directory.Exists(uploadFolder))
                    {
                        Directory.CreateDirectory(uploadFolder);
                    }

                    // Get username from session
                    string username = Session["username"].ToString();

                    // Generate unique filename using username
                    string fileName = "profile_" + username + "_" + Guid.NewGuid().ToString() + fileExt;
                    string filePath = Path.Combine(uploadFolder, fileName);

                    // Save the file
                    fileProfilePicture.SaveAs(filePath);

                    // Update database with profile picture path
                    string relativePath = "~/uploads/profiles/" + fileName;

                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        SqlCommand cmd = new SqlCommand("UPDATE UserTable SET profilepicture = @profilepicture WHERE username = @username", conn);
                        cmd.Parameters.AddWithValue("@profilepicture", relativePath);
                        cmd.Parameters.AddWithValue("@username", username);

                        conn.Open();
                        int result = cmd.ExecuteNonQuery();

                        if (result > 0)
                        {
                            // Update both images on page
                            SetProfilePicture(relativePath);
                            ShowSuccess("Profile picture updated successfully.");
                        }
                        else
                        {
                            ShowError("Failed to update profile picture.");
                        }
                    }
                }
                catch (Exception ex)
                {
                    ShowError("Error uploading profile picture: " + ex.Message);
                }
            }
            else
            {
                ShowError("Please select a file to upload.");
            }
        }

        protected void btnSaveProfile_Click(object sender, EventArgs e)
        {
            // Get username from session
            string username = Session["username"].ToString();

            // Check if password is being changed
            bool isChangingPassword = !string.IsNullOrEmpty(txtCurrentPassword.Text) &&
                                    !string.IsNullOrEmpty(txtNewPassword.Text) &&
                                    !string.IsNullOrEmpty(txtConfirmPassword.Text);

            // Validate password change if applicable
            if (isChangingPassword)
            {
                // Check if new password and confirm password match
                if (txtNewPassword.Text != txtConfirmPassword.Text)
                {
                    ShowError("New password and confirm password do not match.");
                    return;
                }

                // Verify current password using Base64 verification
                bool isCurrentPasswordValid = false;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("SELECT password FROM UserTable WHERE username = @username", conn);
                    cmd.Parameters.AddWithValue("@username", username);

                    conn.Open();
                    string storedEncodedPassword = Convert.ToString(cmd.ExecuteScalar());

                    // Use Base64 verification method
                    isCurrentPasswordValid = VerifyBase64Password(txtCurrentPassword.Text, storedEncodedPassword);
                }

                if (!isCurrentPasswordValid)
                {
                    ShowError("Current password is incorrect.");
                    return;
                }
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "UPDATE UserTable SET fullname = @FullName, email = @Email, dateOfBirth = @DateOfBirth";

                    // Add password update if changing password
                    if (isChangingPassword)
                    {
                        sql += ", password = @Password";
                    }

                    sql += " WHERE username = @Username";

                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@FullName", txtFullName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());

                    // Handle Date of Birth
                    if (!string.IsNullOrEmpty(txtDateOfBirth.Text))
                    {
                        cmd.Parameters.AddWithValue("@DateOfBirth", DateTime.Parse(txtDateOfBirth.Text));
                    }
                    else
                    {
                        cmd.Parameters.AddWithValue("@DateOfBirth", DBNull.Value);
                    }

                    if (isChangingPassword)
                    {
                        // Encode new password using Base64
                        string encodedPassword = EncodePasswordBase64(txtNewPassword.Text);
                        cmd.Parameters.AddWithValue("@Password", encodedPassword);
                    }

                    cmd.Parameters.AddWithValue("@Username", username);

                    conn.Open();
                    int result = cmd.ExecuteNonQuery();

                    if (result > 0)
                    {
                        ShowSuccess("Profile updated successfully.");

                        // Clear password fields after successful update
                        txtCurrentPassword.Text = "";
                        txtNewPassword.Text = "";
                        txtConfirmPassword.Text = "";
                    }
                    else
                    {
                        ShowError("Failed to update profile.");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error updating profile: " + ex.Message);
            }
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            // Redirect back to dashboard
            Response.Redirect("Lecture - Dashboard.aspx");
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Lecture - Login.aspx");
        }

        protected void btnUpdateProfile_Click(object sender, EventArgs e)
        {
            string username = Session["username"].ToString();

            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Update user information in the database including Date of Birth
                    SqlCommand cmd = new SqlCommand(
                        "UPDATE UserTable SET " +
                        "fullname = @FullName, " +
                        "email = @Email, " +
                        "dateOfBirth = @DateOfBirth " +
                        "WHERE username = @Username", conn);

                    cmd.Parameters.AddWithValue("@FullName", txtFullName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                    cmd.Parameters.AddWithValue("@Username", username);

                    // Handle Date of Birth
                    if (!string.IsNullOrEmpty(txtDateOfBirth.Text))
                    {
                        cmd.Parameters.AddWithValue("@DateOfBirth", DateTime.Parse(txtDateOfBirth.Text));
                    }
                    else
                    {
                        cmd.Parameters.AddWithValue("@DateOfBirth", DBNull.Value);
                    }

                    conn.Open();
                    int result = cmd.ExecuteNonQuery();

                    if (result > 0)
                    {
                        // Update sidebar username
                        lblSidebarUserName.Text = txtFullName.Text.Trim();

                        // Show success message
                        ShowSuccessMessage("Profile successfully updated.");
                    }
                    else
                    {
                        ShowErrorMessage("Failed to update profile. Please try again.");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowErrorMessage("Error updating profile: " + ex.Message);
            }
        }

        protected void btnDeleteProfilePic_Click(object sender, EventArgs e)
        {
            try
            {
                // Use username instead of lecturerId for consistency
                string username = Session["username"].ToString();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Get current profile picture path to delete the file
                    string getCurrentPicQuery = "SELECT ProfilePicture FROM UserTable WHERE username = @username";
                    SqlCommand getCurrentCmd = new SqlCommand(getCurrentPicQuery, conn);
                    getCurrentCmd.Parameters.AddWithValue("@username", username);

                    conn.Open();
                    string currentPicPath = Convert.ToString(getCurrentCmd.ExecuteScalar());

                    // Delete the profile picture from database
                    string sql = "UPDATE UserTable SET ProfilePicture = NULL WHERE username = @username";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@username", username);

                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        // Delete physical file if it exists
                        if (!string.IsNullOrEmpty(currentPicPath) && !currentPicPath.Contains("placeholder"))
                        {
                            try
                            {
                                string physicalPath = Server.MapPath(currentPicPath);
                                if (File.Exists(physicalPath))
                                {
                                    File.Delete(physicalPath);
                                }
                            }
                            catch
                            {
                                // Ignore file deletion errors, database update is more important
                            }
                        }

                        // Update UI to show default icons
                        SetProfilePicture("");
                        ShowSuccess("Profile picture deleted successfully!");
                    }
                    else
                    {
                        ShowError("Failed to delete profile picture.");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error: " + ex.Message);
            }
        }

        #region Base64 Password Methods

        /// <summary>
        /// Verifies a password against a stored Base64 encoded password
        /// </summary>
        /// <param name="password">The plain text password to verify</param>
        /// <param name="storedEncodedPassword">The stored Base64 encoded password</param>
        /// <returns>True if password matches, false otherwise</returns>
        private bool VerifyBase64Password(string password, string storedEncodedPassword)
        {
            try
            {
                // Check if the stored value is empty or null
                if (string.IsNullOrEmpty(storedEncodedPassword))
                    return false;

                // Validate that storedEncodedPassword is a valid Base64 string (but not SHA256 hash)
                if (!IsValidBase64Encoding(storedEncodedPassword))
                    return false;

                // Decode the stored Base64 password back to plain text
                string decodedStoredPassword = DecodePasswordBase64(storedEncodedPassword);

                // Compare the plain text passwords
                return string.Equals(password, decodedStoredPassword, StringComparison.Ordinal);
            }
            catch (Exception)
            {
                // If there's an error during decoding or comparison, return false
                return false;
            }
        }

        /// <summary>
        /// Encodes a plain text password to Base64
        /// </summary>
        /// <param name="password">Plain text password</param>
        /// <returns>Base64 encoded password</returns>
        private string EncodePasswordBase64(string password)
        {
            try
            {
                byte[] passwordBytes = Encoding.UTF8.GetBytes(password);
                return Convert.ToBase64String(passwordBytes);
            }
            catch (Exception)
            {
                return string.Empty;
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

        #endregion

        #region Helper Methods

        // Helper methods for displaying messages
        private void ShowSuccess(string message)
        {
            pnlSuccess.Visible = true;
            pnlError.Visible = false;
            lblSuccess.Text = message;
        }

        private void ShowError(string message)
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = true;
            lblError.Text = message;
        }

        // Helper methods for message display
        private void ShowSuccessMessage(string message)
        {
            pnlSuccess.Visible = true;
            pnlError.Visible = false;
            lblSuccess.Text = message;
        }

        private void ShowErrorMessage(string message)
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = true;
            lblError.Text = message;
        }

        #endregion
    }
}