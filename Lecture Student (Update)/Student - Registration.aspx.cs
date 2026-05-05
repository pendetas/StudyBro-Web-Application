using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data.SqlClient;
using System.Configuration;
using System.Text;

namespace Student
{
    public partial class RegistrationStudents : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            try
            {
                // Basic validation
                if (string.IsNullOrEmpty(fullname.Text) ||
                    string.IsNullOrEmpty(username.Text) ||
                    string.IsNullOrEmpty(email.Text) ||
                    string.IsNullOrEmpty(password.Text) ||
                    string.IsNullOrEmpty(userType.SelectedValue) ||
                    string.IsNullOrEmpty(dateOfBirth.Text))
                {
                    lblMessage.ForeColor = System.Drawing.Color.Red;
                    lblMessage.Text = "Please fill in all fields.";
                    return;
                }

                // Validate user type selection
                if (userType.SelectedValue == "")
                {
                    lblMessage.ForeColor = System.Drawing.Color.Red;
                    lblMessage.Text = "Please select a user type.";
                    return;
                }

                // Parse date of birth
                DateTime dob;
                if (!DateTime.TryParse(dateOfBirth.Text, out dob))
                {
                    lblMessage.ForeColor = System.Drawing.Color.Red;
                    lblMessage.Text = "Please enter a valid date of birth.";
                    return;
                }

                // Encode the password using Base64 only
                string encodedPassword = EncodePasswordBase64(password.Text);

                // Create database connection
                string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
                using (SqlConnection connection = new SqlConnection(connectionString))
                {
                    connection.Open();

                    // Updated SQL command to include userType and dateOfBirth
                    string sql = "INSERT INTO UserTable (fullName, username, email, password, userType, dateOfBirth) VALUES (@fullName, @username, @email, @password, @userType, @dateOfBirth)";

                    using (SqlCommand command = new SqlCommand(sql, connection))
                    {
                        // Add parameters including the new fields with Base64 encoded password
                        command.Parameters.AddWithValue("@fullName", fullname.Text.Trim());
                        command.Parameters.AddWithValue("@username", username.Text.Trim());
                        command.Parameters.AddWithValue("@email", email.Text.Trim());
                        command.Parameters.AddWithValue("@password", encodedPassword); // Store Base64 encoded password
                        command.Parameters.AddWithValue("@userType", userType.SelectedValue);
                        command.Parameters.AddWithValue("@dateOfBirth", dob);

                        // Execute the command
                        command.ExecuteNonQuery();
                    }
                }

                // Show success message
                lblMessage.ForeColor = System.Drawing.Color.Green;
                lblMessage.Text = "Registration successful!";

                // Clear the form
                ClearForm();
            }
            catch (SqlException sqlEx)
            {
                // Handle SQL-specific errors
                if (sqlEx.Number == 2627 || sqlEx.Number == 2601) // Duplicate key error
                {
                    lblMessage.ForeColor = System.Drawing.Color.Red;
                    lblMessage.Text = "Username or email already exists. Please choose different credentials.";
                }
                else
                {
                    lblMessage.ForeColor = System.Drawing.Color.Red;
                    lblMessage.Text = "Database error: " + sqlEx.Message;
                }
            }
            catch (Exception ex)
            {
                // Show general error message
                lblMessage.ForeColor = System.Drawing.Color.Red;
                lblMessage.Text = "Error: " + ex.Message;
            }
        }

        /// <summary>
        /// Encodes a password using Base64 encoding only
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
        /// This method can be used during login to verify passwords
        /// </summary>
        /// <param name="encodedPassword">The Base64 encoded password</param>
        /// <returns>Decoded plain text password</returns>
        public static string DecodePasswordBase64(string encodedPassword)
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
        /// This method can be used during login to verify passwords
        /// </summary>
        /// <param name="password">The plain text password to verify</param>
        /// <param name="storedEncodedPassword">The stored Base64 encoded password</param>
        /// <returns>True if password matches, false otherwise</returns>
        public static bool VerifyPassword(string password, string storedEncodedPassword)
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

        private void ClearForm()
        {
            fullname.Text = "";
            username.Text = "";
            email.Text = "";
            password.Text = "";
            userType.SelectedIndex = 0; // Reset to default selection
            dateOfBirth.Text = "";
        }
    }
}