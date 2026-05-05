using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Lecture___Students
{
	public partial class Lecture___Login : System.Web.UI.Page
	{
        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is already logged in
            if (Session["username"] != null)
            {
                Response.Redirect("Lecture - Dashboard.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            try
            {
                // Input validation
                if (string.IsNullOrWhiteSpace(txtUsername.Text) || string.IsNullOrWhiteSpace(txtPassword.Text))
                {
                    ShowMessage("Please enter both username and password.", true);
                    return;
                }

                using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString))
                {
                    con.Open();

                    // Modified query to include UserType validation for Lecturers
                    string query = "SELECT fullName, UserId, password, UserType FROM UserTable WHERE username = @username AND UserType = @userType";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@username", txtUsername.Text.Trim());
                        cmd.Parameters.AddWithValue("@userType", "Lecturer"); // Only allow Lecturer UserType

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                string storedEncodedPassword = reader["password"].ToString();
                                string fullName = reader["fullName"].ToString();
                                string lecturerId = reader["UserId"].ToString();
                                string userType = reader["UserType"].ToString();

                                // Verify that UserType is indeed "Lecturer" (double-check)
                                if (!string.Equals(userType, "Lecturer", StringComparison.OrdinalIgnoreCase))
                                {
                                    ShowMessage("Access denied. This login is only for lecturers.", true);
                                    return;
                                }

                                // Only accept Base64 encoded password verification
                                if (VerifyBase64Password(txtPassword.Text, storedEncodedPassword))
                                {
                                    // Login successful - store user info in session
                                    Session["username"] = txtUsername.Text.Trim();
                                    Session["fullName"] = fullName;
                                    Session["lecturerId"] = lecturerId;
                                    Session["userType"] = userType; // Store UserType in session
                                    Session["loginTime"] = DateTime.Now;
                                    Session["loginSuccess"] = "true";

                                    // Redirect to lecturer dashboard
                                    Response.Redirect("Lecture - Dashboard.aspx");
                                }
                                else
                                {
                                    ShowMessage("Invalid username or password!", true);
                                }
                            }
                            else
                            {
                                // User not found or not a lecturer
                                ShowMessage("Invalid credentials or access denied. Only lecturers can login here.", true);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Login error: " + ex.Message, true);
            }
        }

        /// <summary>
        /// Verifies a password against a stored Base64 encoded password - ONLY accepts Base64 encoded passwords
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

        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Visible = true;
            lblMessage.Text = message;
            lblMessage.ForeColor = isError ? System.Drawing.Color.Red : System.Drawing.Color.Green;
        }
    }
}