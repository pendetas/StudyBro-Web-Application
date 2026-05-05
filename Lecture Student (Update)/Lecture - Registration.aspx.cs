using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data.SqlClient;
using System.Configuration;


namespace Lecture___Students
{
	public partial class Lecture___Registration : System.Web.UI.Page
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

                // Create database connection
                string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
                using (SqlConnection connection = new SqlConnection(connectionString))
                {
                    connection.Open();

                    // Updated SQL command to include userType and dateOfBirth
                    string sql = "INSERT INTO UserTable (fullName, username, email, password, userType, dateOfBirth) VALUES (@fullName, @username, @email, @password, @userType, @dateOfBirth)";

                    using (SqlCommand command = new SqlCommand(sql, connection))
                    {
                        // Add parameters including the new fields
                        command.Parameters.AddWithValue("@fullName", fullname.Text.Trim());
                        command.Parameters.AddWithValue("@username", username.Text.Trim());
                        command.Parameters.AddWithValue("@email", email.Text.Trim());
                        command.Parameters.AddWithValue("@password", password.Text);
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