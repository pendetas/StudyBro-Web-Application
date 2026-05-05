using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Web;

namespace StudyBro
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is already logged in
            if (Session["username"] != null)
            {
                // Redirect based on user type stored in session
                string userType = Session["userType"]?.ToString();
                RedirectToDashboard(userType);
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            try
            {
                // Input validation
                if (string.IsNullOrWhiteSpace(txtUsername.Text) ||
                    string.IsNullOrWhiteSpace(txtPassword.Text) ||
                    ddlUserType.SelectedValue == "0")
                {
                    ShowMessage("Please enter username, password, and select user type.", true);
                    return;
                }

                string selectedUserType = ddlUserType.SelectedValue;

                using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString))
                {
                    con.Open();

                    // Check if username and password are correct
                    string checkCredentialsQuery = "SELECT fullName, UserId, UserType FROM UserTable WHERE username = @username AND password = @password";

                    using (SqlCommand cmd = new SqlCommand(checkCredentialsQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@username", txtUsername.Text.Trim());
                        cmd.Parameters.AddWithValue("@password", txtPassword.Text);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // Credentials are correct - now check user type
                                string fullName = reader["fullName"].ToString();
                                string userId = reader["UserId"].ToString();
                                string actualUserType = reader["UserType"].ToString();

                                if (actualUserType.Equals(selectedUserType, StringComparison.OrdinalIgnoreCase))
                                {
                                    // Login successful - correct credentials and user type
                                    SetUserSession(txtUsername.Text.Trim(), fullName, userId, actualUserType);

                                    ShowMessage($"Welcome back, {fullName}!", false);

                                    // Redirect after a short delay
                                    string redirectScript = $@"
                                        setTimeout(function() {{
                                            window.location.href = '{GetDashboardUrl(actualUserType)}';
                                        }}, 1500);";

                                    ClientScript.RegisterStartupScript(this.GetType(), "redirect", redirectScript, true);
                                }
                                else
                                {
                                    // Correct credentials but wrong user type selected
                                    ShowMessage($"Invalid user type. This account is registered as a {actualUserType}, but you selected {selectedUserType}.", true);
                                }
                            }
                            else
                            {
                                // Invalid credentials - check if username exists
                                reader.Close();

                                string checkUsernameQuery = "SELECT UserType FROM UserTable WHERE username = @username";
                                using (SqlCommand checkCmd = new SqlCommand(checkUsernameQuery, con))
                                {
                                    checkCmd.Parameters.AddWithValue("@username", txtUsername.Text.Trim());

                                    object result = checkCmd.ExecuteScalar();
                                    if (result != null)
                                    {
                                        // Username exists but password is wrong
                                        ShowMessage("Invalid password. Please check your password and try again.", true);
                                    }
                                    else
                                    {
                                        // Username doesn't exist
                                        ShowMessage("Username not found. Please check your username or register for a new account.", true);
                                    }
                                }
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

        private void SetUserSession(string username, string fullName, string userId, string userType)
        {
            // Store user info in session
            Session["username"] = username;
            Session["fullName"] = fullName;
            Session["userId"] = userId;
            Session["userType"] = userType;
            Session["loginTime"] = DateTime.Now;
            Session["loginSuccess"] = "true";

            // Set user-type specific session variables for backward compatibility
            if (userType.Equals("Student", StringComparison.OrdinalIgnoreCase))
            {
                Session["studentId"] = userId;
            }
            else if (userType.Equals("Lecturer", StringComparison.OrdinalIgnoreCase))
            {
                Session["lecturerId"] = userId;
            }
        }

        private string GetDashboardUrl(string userType)
        {
            switch (userType.ToLower())
            {
                case "student":
                    return "Student - Dashboard.aspx";
                case "lecturer":
                    return "Lecture - Dashboard.aspx";
                case "admin":
                    return "Admin - Dashboard.aspx";
                default:
                    return "Login.aspx";
            }
        }

        private void RedirectToDashboard(string userType)
        {
            if (!string.IsNullOrEmpty(userType))
            {
                Response.Redirect(GetDashboardUrl(userType), false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        protected void ddlUserType_SelectedIndexChanged(object sender, EventArgs e)
        {
            // Clear any previous error messages when user type changes
            lblMessage.Visible = false;
        }

        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Visible = true;
            lblMessage.Text = message;

            // Apply the same styling as your original Student-Login.aspx
            if (isError)
            {
                lblMessage.CssClass = "message error";
            }
            else
            {
                lblMessage.CssClass = "message success";
            }

            // Auto-hide success messages after 3 seconds
            if (!isError)
            {
                string hideScript = @"
                    setTimeout(function() {
                        var msgLabel = document.getElementById('" + lblMessage.ClientID + @"');
                        if (msgLabel) msgLabel.style.display = 'none';
                    }, 3000);";

                ClientScript.RegisterStartupScript(this.GetType(), "hideMessage", hideScript, true);
            }
        }
    }
}