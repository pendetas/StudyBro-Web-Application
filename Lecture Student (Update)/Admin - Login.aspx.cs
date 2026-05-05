using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Runtime.Remoting.Messaging;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Lecture_Student_Update
{
    public partial class Admin___Login : System.Web.UI.Page
    {
        // Fixed connection string reference
        private string connStr = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            System.Diagnostics.Debug.WriteLine("=== LOGIN PAGE LOAD ===");
            System.Diagnostics.Debug.WriteLine($"IsPostBack: {IsPostBack}");
            System.Diagnostics.Debug.WriteLine($"Current UserID: {Session["UserID"]}");

            // Jika user sudah login, redirect ke dashboard
            if (Session["UserID"] != null && Session["Role"] != null)
            {
                if (Session["Role"].ToString().Equals("Admin", StringComparison.OrdinalIgnoreCase))
                {
                    Response.Redirect("~/Admin - Forum.aspx", true);
                    return;
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            // Clear previous messages
            litMessage.Text = "";

            // 1. Validate input fields
            if (string.IsNullOrWhiteSpace(txtUsername.Text) || string.IsNullOrWhiteSpace(txtPassword.Text))
            {
                ShowMessage("Please enter both username/email and password.", "error");
                return;
            }

            string usernameOrEmail = txtUsername.Text.Trim();
            string password = txtPassword.Text;

            // 2. Attempt to authenticate user
            try
            {
                using (SqlConnection con = new SqlConnection(connStr))
                {
                    con.Open();

                    // Query to find user by username or email - Updated for UserTable structure
                    string query = @"SELECT [UserId], [FullName], [Username], [Email], [Password], [UserType], [DateOfBirth]
                                   FROM [dbo].[UserTable] 
                                   WHERE ([Username] = @UsernameOrEmail OR [Email] = @UsernameOrEmail)";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@UsernameOrEmail", usernameOrEmail);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // User found, check password
                                string storedPassword = reader["Password"].ToString();
                                string userType = reader["UserType"].ToString();

                                // Check if user is admin
                                if (userType.ToLower() != "admin")
                                {
                                    ShowMessage("Access denied. Admin privileges required.", "error");
                                    txtPassword.Text = "";
                                    txtUsername.Focus();
                                    return;
                                }

                                // Check password using Base64 verification
                                if (VerifyPasswordBase64(password, storedPassword))
                                {
                                    // Password matches - successful login
                                    int userId = Convert.ToInt32(reader["UserId"]);
                                    string fullName = reader["FullName"].ToString();
                                    string username = reader["Username"].ToString();
                                    string email = reader["Email"].ToString();
                                    DateTime? dateOfBirth = reader["DateOfBirth"] as DateTime?;

                                    // Store user information in session - Updated session keys
                                    Session["UserID"] = userId; // Keep consistent with other pages
                                    Session["UserId"] = userId; // Alternative key for compatibility
                                    Session["FullName"] = fullName;
                                    Session["Username"] = username;
                                    Session["Email"] = email;
                                    Session["UserType"] = userType;
                                    Session["Role"] = userType; // Add Role for consistency
                                    if (dateOfBirth.HasValue)
                                        Session["DateOfBirth"] = dateOfBirth.Value;
                                    Session["LoginTime"] = DateTime.Now;

                                    // Handle "Remember Me" functionality
                                    if (chkRememberMe.Checked)
                                    {
                                        Response.Cookies["RememberedUsername"].Value = username;
                                        Response.Cookies["RememberedUsername"].Expires = DateTime.Now.AddDays(30);
                                        Response.Cookies["RememberedUsername"].HttpOnly = true;
                                    }
                                    else
                                    {
                                        if (Request.Cookies["RememberedUsername"] != null)
                                        {
                                            Response.Cookies["RememberedUsername"].Expires = DateTime.Now.AddDays(-1);
                                        }
                                    }

                                    // Update last login time in database
                                    UpdateLastLoginTime(userId);

                                    // Show welcome message and redirect to dashboard
                                    ShowWelcomeMessageAndRedirect(fullName);
                                }
                                else
                                {
                                    // Password doesn't match
                                    ShowMessage("Invalid username/email or password.", "error");
                                    txtPassword.Text = "";
                                    txtPassword.Focus();
                                }
                            }
                            else
                            {
                                // User not found
                                ShowMessage("User not found.", "error");
                                txtPassword.Text = "";
                                txtUsername.Focus();
                            }
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                // Handle database connection errors
                string errorMessage = "Database connection error: ";

                switch (ex.Number)
                {
                    case 2:
                        errorMessage += "Cannot connect to database. Please try again later.";
                        break;
                    case 18456:
                        errorMessage += "Database authentication failed.";
                        break;
                    case 208:
                        errorMessage += "User table not found in database.";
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
                System.Diagnostics.Debug.WriteLine("Login Error: " + ex.ToString());
            }
        }

        /// <summary>
        /// Verifies a password against a stored Base64 encoded password
        /// Simplified version - just decode and compare
        /// </summary>
        /// <param name="inputPassword">The plain text password to verify</param>
        /// <param name="storedEncodedPassword">The stored Base64 encoded password</param>
        /// <returns>True if password matches, false otherwise</returns>
        private bool VerifyPasswordBase64(string inputPassword, string storedEncodedPassword)
        {
            try
            {
                System.Diagnostics.Debug.WriteLine($"=== PASSWORD VERIFICATION ===");
                System.Diagnostics.Debug.WriteLine($"Input Password: '{inputPassword}'");
                System.Diagnostics.Debug.WriteLine($"Stored Password: '{storedEncodedPassword}'");

                // First, try to decode the stored password as Base64
                string decodedStoredPassword;
                try
                {
                    byte[] passwordBytes = Convert.FromBase64String(storedEncodedPassword);
                    decodedStoredPassword = Encoding.UTF8.GetString(passwordBytes);
                    System.Diagnostics.Debug.WriteLine($"Successfully decoded Base64: '{decodedStoredPassword}'");
                }
                catch (Exception decodeEx)
                {
                    System.Diagnostics.Debug.WriteLine($"Base64 decode failed: {decodeEx.Message}");
                    System.Diagnostics.Debug.WriteLine("Stored password is not valid Base64 - REJECTING");
                    return false;
                }

                // Compare the plain text passwords
                bool isMatch = string.Equals(inputPassword, decodedStoredPassword, StringComparison.Ordinal);

                System.Diagnostics.Debug.WriteLine($"Password Match: {isMatch}");
                System.Diagnostics.Debug.WriteLine($"=== END VERIFICATION ===");

                return isMatch;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Password verification error: {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// Validates that a string is a proper Base64 encoding (but NOT a SHA256 hash)
        /// STRICT validation - rejects anything that's not proper Base64
        /// </summary>
        /// <param name="encodedPassword">The encoded password to validate</param>
        /// <returns>True if valid Base64 encoding format, false otherwise</returns>
        private bool IsValidBase64Encoding(string encodedPassword)
        {
            try
            {
                // Reject empty or null strings
                if (string.IsNullOrEmpty(encodedPassword))
                {
                    System.Diagnostics.Debug.WriteLine("REJECTED: Password is null or empty");
                    return false;
                }

                // Reject strings that look like SHA256 hashes (exactly 44 characters)
                // This ensures we reject old SHA256+Base64 passwords
                if (encodedPassword.Length == 44)
                {
                    System.Diagnostics.Debug.WriteLine($"REJECTED: Password looks like SHA256 hash (44 chars): '{encodedPassword}'");
                    return false;
                }

                // Reject passwords that are clearly plain text (common patterns)
                if (IsLikelyPlainTextPassword(encodedPassword))
                {
                    System.Diagnostics.Debug.WriteLine($"REJECTED: Password appears to be plain text: '{encodedPassword}'");
                    return false;
                }

                // Check if it's valid Base64 by trying to decode it
                byte[] data = Convert.FromBase64String(encodedPassword);

                // Must have some data
                if (data.Length == 0)
                {
                    System.Diagnostics.Debug.WriteLine("REJECTED: Base64 decoding produced empty data");
                    return false;
                }

                // Try to convert back to string to ensure it's valid UTF8
                string decodedString = Encoding.UTF8.GetString(data);

                // Just check if we got a non-empty string back
                bool isValid = !string.IsNullOrEmpty(decodedString);

                if (isValid)
                {
                    System.Diagnostics.Debug.WriteLine($"ACCEPTED: Valid Base64 password: '{encodedPassword}' -> '{decodedString}'");
                }

                return isValid;
            }
            catch (Exception ex)
            {
                // If Base64 decoding fails, it's not a valid Base64 encoding
                System.Diagnostics.Debug.WriteLine($"REJECTED: Base64 validation failed: {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// Checks if a string looks like a plain text password (not Base64 encoded)
        /// </summary>
        /// <param name="password">The password string to check</param>
        /// <returns>True if it looks like plain text, false if it could be Base64</returns>
        private bool IsLikelyPlainTextPassword(string password)
        {
            // Common plain text password patterns that should be rejected

            // 1. Very short passwords (Base64 encoded passwords are usually longer)
            if (password.Length < 8)
                return true;

            // 2. Contains only lowercase letters (very unlikely in Base64)
            if (password.All(c => char.IsLower(c)))
                return true;

            // 3. Contains spaces (Base64 doesn't contain spaces)
            if (password.Contains(" "))
                return true;

            // 4. Contains only alphanumeric without Base64 characters (+, /, =)
            if (password.All(c => char.IsLetterOrDigit(c)) &&
                !password.Contains("+") && !password.Contains("/") && !password.Contains("="))
            {
                // Check if it's a simple alphanumeric password
                if (password.Length <= 12)
                    return true;
            }

            // 5. Common password patterns
            string lowerPassword = password.ToLower();
            string[] commonPatterns = {
                "password", "admin", "123456", "qwerty", "letmein",
                "welcome", "monkey", "dragon", "master", "shadow"
            };

            if (commonPatterns.Any(pattern => lowerPassword.Contains(pattern)))
                return true;

            return false;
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
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Base64 decode error: {ex.Message}");
                // If decoding fails, return empty string
                return string.Empty;
            }
        }

        /// <summary>
        /// Encodes a password using Base64 encoding (for compatibility)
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

        // Method to show welcome message and redirect to Admin Dashboard
        private void ShowWelcomeMessageAndRedirect(string fullName)
        {
            // Show welcome message
            ShowMessage($"Welcome back, {fullName}! You will be redirected to the dashboard shortly...", "success");

            // Clear password field
            txtPassword.Text = "";

            // JavaScript to redirect after 2 seconds
            string script = @"
                <script type='text/javascript'>
                    setTimeout(function() {
                        window.location.href = 'Admin - Dashboard.aspx';
                    }, 2000);
                </script>";

            ClientScript.RegisterStartupScript(this.GetType(), "redirect", script);
        }

        // Helper method to display messages
        private void ShowMessage(string message, string type)
        {
            string encodedMessage = Server.HtmlEncode(message);
            litMessage.Text = $"<div class='message {type}'>{encodedMessage}</div>";
        }

        // Method to update last login time in database - Updated for UserTable
        private void UpdateLastLoginTime(int userId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connStr))
                {
                    con.Open();

                    // Check if LastLogin column exists, if not, add it
                    string checkColumnQuery = @"IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
                                              WHERE TABLE_NAME = 'UserTable' AND COLUMN_NAME = 'LastLogin')
                                              BEGIN
                                                  ALTER TABLE [dbo].[UserTable] ADD [LastLogin] datetime NULL
                                              END";

                    using (SqlCommand checkCmd = new SqlCommand(checkColumnQuery, con))
                    {
                        checkCmd.ExecuteNonQuery();
                    }

                    // Update last login time - Updated column name
                    string updateQuery = "UPDATE [dbo].[UserTable] SET [LastLogin] = @LastLogin WHERE [UserId] = @UserId";

                    using (SqlCommand updateCmd = new SqlCommand(updateQuery, con))
                    {
                        updateCmd.Parameters.AddWithValue("@LastLogin", DateTime.Now);
                        updateCmd.Parameters.AddWithValue("@UserId", userId);
                        updateCmd.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("LastLogin update error: " + ex.Message);
            }
        }

        // Logout button click event
        protected void btnLogout_Click(object sender, EventArgs e)
        {
            // Clear all session data
            Session.Clear();
            Session.Abandon();

            // Clear remember me cookie
            if (Request.Cookies["RememberedUsername"] != null)
            {
                Response.Cookies["RememberedUsername"].Expires = DateTime.Now.AddDays(-1);
            }

            // Show logout message
            ShowMessage("You have been logged out successfully.", "info");

            // Reset form
            txtUsername.Text = "";
            txtPassword.Text = "";
            chkRememberMe.Checked = false;
            txtUsername.Focus();
        }

        // Page PreRender event to handle "Remember Me" functionality
        protected override void OnPreRender(EventArgs e)
        {
            if (Request.Cookies["RememberedUsername"] != null &&
                string.IsNullOrEmpty(txtUsername.Text) &&
                Session["UserId"] == null)
            {
                txtUsername.Text = Request.Cookies["RememberedUsername"].Value;
                chkRememberMe.Checked = true;
                txtPassword.Focus();
            }

            base.OnPreRender(e);
        }
    }
}