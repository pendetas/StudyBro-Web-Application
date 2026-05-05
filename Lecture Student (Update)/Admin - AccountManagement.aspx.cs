using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Data;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;

namespace Lecture_Student_Update
{
    public partial class Admin___AccountManagement : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (!IsUserLoggedIn())
            {
                Response.Redirect("Admin - Login.aspx");
                return;
            }

            // Check if user has admin privileges
            if (!IsAdmin())
            {
                Response.Redirect("Admin - Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadUsers();
                LoadUserProfile();
            }
        }

        private void LoadUserProfile()
        {
            try
            {
                // Get the current user's ID from session
                string currentUserId = Session["UserID"]?.ToString() ?? Session["UserId"]?.ToString();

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

                                    // Update the sidebar username label (using the matching ID from Dashboard)
                                    lblAdminName.Text = displayName;

                                    // Update profile picture if available
                                    string profilePicture = reader["ProfilePicture"]?.ToString();
                                    if (!string.IsNullOrEmpty(profilePicture))
                                    {
                                        imgSidebarAvatar.ImageUrl = profilePicture;
                                        imgSidebarAvatar.Visible = true;
                                        // Hide the default icon
                                        defaultIconDiv.Visible = false;
                                    }
                                    else
                                    {
                                        // Show default icon, hide profile image
                                        imgSidebarAvatar.Visible = false;
                                        defaultIconDiv.Visible = true;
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
                lblAdminName.Text = "Admin User";
                imgSidebarAvatar.Visible = false;
                defaultIconDiv.Visible = true;
            }
        }

        // Check if user is logged in
        private bool IsUserLoggedIn()
        {
            return Session["UserID"] != null ||
                   Session["UserId"] != null ||
                   Session["Username"] != null ||
                   Session["LoggedIn"] != null ||
                   Session["User"] != null;
        }

        // FIXED: Enhanced admin check with better logging
        private bool IsAdmin()
        {
            try
            {
                // Log session values for debugging
                System.Diagnostics.Debug.WriteLine($"Session Role: {Session["Role"]}");
                System.Diagnostics.Debug.WriteLine($"Session UserType: {Session["UserType"]}");

                if (Session["Role"] != null)
                {
                    string role = Session["Role"].ToString().ToLower().Trim();
                    System.Diagnostics.Debug.WriteLine($"Checking Role: '{role}'");
                    return role == "admin";
                }

                if (Session["UserType"] != null)
                {
                    string userType = Session["UserType"].ToString().ToLower().Trim();
                    System.Diagnostics.Debug.WriteLine($"Checking UserType: '{userType}'");
                    return userType == "admin";
                }

                // If no role is set, check database directly
                string currentUserId = Session["UserID"]?.ToString() ?? Session["UserId"]?.ToString();
                if (!string.IsNullOrEmpty(currentUserId))
                {
                    using (SqlConnection con = new SqlConnection(connectionString))
                    {
                        string query = "SELECT UserType FROM [dbo].[UserTable] WHERE UserId = @UserId";
                        using (SqlCommand cmd = new SqlCommand(query, con))
                        {
                            cmd.Parameters.AddWithValue("@UserId", currentUserId);
                            con.Open();
                            object result = cmd.ExecuteScalar();
                            if (result != null)
                            {
                                string dbUserType = result.ToString().ToLower().Trim();
                                System.Diagnostics.Debug.WriteLine($"DB UserType: '{dbUserType}'");
                                return dbUserType == "admin";
                            }
                        }
                    }
                }

                return false; // Changed from true to false for security
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Error in IsAdmin(): {ex.Message}");
                return false;
            }
        }

        private void LoadUsers(string userTypeFilter = "", string searchTerm = "")
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    string query = @"SELECT UserId, FullName, Username, Email, UserType, 
                                   DateOfBirth, ProfilePicture 
                                   FROM [dbo].[UserTable] WHERE 1=1";

                    if (!string.IsNullOrEmpty(userTypeFilter))
                    {
                        query += " AND UserType = @UserType";
                    }

                    if (!string.IsNullOrEmpty(searchTerm))
                    {
                        query += " AND (FullName LIKE @Search OR Username LIKE @Search OR Email LIKE @Search)";
                    }

                    query += " ORDER BY UserId DESC";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        if (!string.IsNullOrEmpty(userTypeFilter))
                        {
                            cmd.Parameters.AddWithValue("@UserType", userTypeFilter);
                        }

                        if (!string.IsNullOrEmpty(searchTerm))
                        {
                            cmd.Parameters.AddWithValue("@Search", "%" + searchTerm + "%");
                        }

                        con.Open();
                        SqlDataAdapter da = new SqlDataAdapter(cmd);
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        gvUsers.DataSource = dt;
                        gvUsers.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading users: " + ex.Message, "danger");
            }
        }

        protected void ddlRoleFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadUsers(ddlRoleFilter.SelectedValue, txtSearch.Text.Trim());
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadUsers(ddlRoleFilter.SelectedValue, txtSearch.Text.Trim());
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int userId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "EditUser")
            {
                LoadUserForEdit(userId);
                ScriptManager.RegisterStartupScript(this, GetType(), "showEditModal", "showEditModal();", true);
            }
            else if (e.CommandName == "DeleteUser")
            {
                DeleteUser(userId);
            }
        }

        protected void gvUsers_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                // Handle profile picture display in the table
                Panel pnlProfileImage = e.Row.FindControl("pnlProfileImage") as Panel;
                Image imgProfile = e.Row.FindControl("imgProfile") as Image;

                if (pnlProfileImage != null && imgProfile != null)
                {
                    DataRowView rowView = (DataRowView)e.Row.DataItem;
                    string profilePicture = rowView["ProfilePicture"]?.ToString();

                    if (!string.IsNullOrEmpty(profilePicture))
                    {
                        imgProfile.ImageUrl = profilePicture;
                        imgProfile.Visible = true;
                    }
                    else
                    {
                        imgProfile.Visible = false;
                        // The default icon div will show via CSS styling
                    }
                }
            }
        }

        public string GetRoleBadgeClass(string userType)
        {
            switch (userType?.ToLower())
            {
                case "admin":
                    return "role-admin";
                case "lecturer":
                    return "role-lecturer";
                case "student":
                    return "role-student";
                default:
                    return "role-user";
            }
        }

        // ADDED: Simple Base64 password encoding method
        private string HashPassword(string password)
        {
            try
            {
                // Convert the password string to bytes using UTF8 encoding
                byte[] passwordBytes = Encoding.UTF8.GetBytes(password);

                // Convert the byte array to a Base64 string
                return Convert.ToBase64String(passwordBytes);
            }
            catch (Exception)
            {
                // If encoding fails, return empty string
                return string.Empty;
            }
        }

        // ADDED: Method to verify password against Base64 encoded password
        private bool VerifyPassword(string password, string hash)
        {
            return VerifyBase64Password(password, hash);
        }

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

        // ADDED: Method to check if user has foreign key dependencies
        private bool HasUserDependencies(int userId, out string dependencyMessage)
        {
            dependencyMessage = "";
            List<string> dependencies = new List<string>();

            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();

                    // Check for course enrollments
                    string courseQuery = "SELECT COUNT(*) FROM [dbo].[CourseEnrollments] WHERE UserId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(courseQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int courseCount = (int)cmd.ExecuteScalar();
                        if (courseCount > 0)
                        {
                            dependencies.Add($"{courseCount} course enrollment(s)");
                        }
                    }

                    // Check for forum posts
                    string forumQuery = "SELECT COUNT(*) FROM [dbo].[ForumPosts] WHERE UserId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(forumQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int forumCount = (int)cmd.ExecuteScalar();
                        if (forumCount > 0)
                        {
                            dependencies.Add($"{forumCount} forum post(s)");
                        }
                    }

                    // Check for quiz attempts
                    string quizQuery = "SELECT COUNT(*) FROM [dbo].[QuizAttempts] WHERE UserId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(quizQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int quizCount = (int)cmd.ExecuteScalar();
                        if (quizCount > 0)
                        {
                            dependencies.Add($"{quizCount} quiz attempt(s)");
                        }
                    }

                    // Check for assignments
                    string assignmentQuery = "SELECT COUNT(*) FROM [dbo].[AssignmentSubmissions] WHERE UserId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(assignmentQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int assignmentCount = (int)cmd.ExecuteScalar();
                        if (assignmentCount > 0)
                        {
                            dependencies.Add($"{assignmentCount} assignment submission(s)");
                        }
                    }

                    // Check for created courses (if lecturer)
                    string createdCoursesQuery = "SELECT COUNT(*) FROM [dbo].[Courses] WHERE CreatedBy = @UserId OR LecturerId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(createdCoursesQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int createdCoursesCount = (int)cmd.ExecuteScalar();
                        if (createdCoursesCount > 0)
                        {
                            dependencies.Add($"{createdCoursesCount} created/managed course(s)");
                        }
                    }

                    // Check for study groups
                    string studyGroupQuery = "SELECT COUNT(*) FROM [dbo].[StudyGroups] WHERE CreatedBy = @UserId";
                    using (SqlCommand cmd = new SqlCommand(studyGroupQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int studyGroupCount = (int)cmd.ExecuteScalar();
                        if (studyGroupCount > 0)
                        {
                            dependencies.Add($"{studyGroupCount} study group(s)");
                        }
                    }

                    // Check for study group memberships
                    string studyGroupMemberQuery = "SELECT COUNT(*) FROM [dbo].[StudyGroupMembers] WHERE UserId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(studyGroupMemberQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int memberCount = (int)cmd.ExecuteScalar();
                        if (memberCount > 0)
                        {
                            dependencies.Add($"{memberCount} study group membership(s)");
                        }
                    }

                    // Check for announcements
                    string announcementQuery = "SELECT COUNT(*) FROM [dbo].[Announcements] WHERE CreatedBy = @UserId";
                    using (SqlCommand cmd = new SqlCommand(announcementQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int announcementCount = (int)cmd.ExecuteScalar();
                        if (announcementCount > 0)
                        {
                            dependencies.Add($"{announcementCount} announcement(s)");
                        }
                    }

                    // Check for grades given (if lecturer)
                    string gradesQuery = "SELECT COUNT(*) FROM [dbo].[Grades] WHERE GradedBy = @UserId";
                    using (SqlCommand cmd = new SqlCommand(gradesQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int gradesCount = (int)cmd.ExecuteScalar();
                        if (gradesCount > 0)
                        {
                            dependencies.Add($"{gradesCount} grade(s) assigned");
                        }
                    }

                    // Check for student grades received
                    string studentGradesQuery = "SELECT COUNT(*) FROM [dbo].[Grades] WHERE StudentId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(studentGradesQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        int studentGradesCount = (int)cmd.ExecuteScalar();
                        if (studentGradesCount > 0)
                        {
                            dependencies.Add($"{studentGradesCount} grade record(s)");
                        }
                    }
                }

                if (dependencies.Count > 0)
                {
                    dependencyMessage = "This account is currently in use and has the following dependencies: " +
                                      string.Join(", ", dependencies) +
                                      ". Please transfer or remove these records before deleting the account.";
                    return true;
                }

                return false;
            }
            catch (Exception ex)
            {
                // If we can't check dependencies due to table not existing or other errors,
                // we'll still attempt to delete and let the database handle the constraint
                System.Diagnostics.Debug.WriteLine($"Error checking dependencies: {ex.Message}");
                return false;
            }
        }

        private bool IsUsernameExistsForOtherUsers(string username, int currentUserId = 0)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    string query = "SELECT COUNT(*) FROM [dbo].[UserTable] WHERE LOWER([Username]) = LOWER(@Username)";

                    if (currentUserId > 0)
                    {
                        query += " AND UserId != @UserId";
                    }

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@Username", username.Trim());
                        if (currentUserId > 0)
                        {
                            cmd.Parameters.AddWithValue("@UserId", currentUserId);
                        }

                        con.Open();
                        int count = (int)cmd.ExecuteScalar();
                        return count > 0;
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error checking username availability: " + ex.Message, "danger");
                return true;
            }
        }

        private bool IsEmailExistsForOtherUsers(string email, int currentUserId = 0)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    string query = "SELECT COUNT(*) FROM [dbo].[UserTable] WHERE LOWER([Email]) = LOWER(@Email)";

                    if (currentUserId > 0)
                    {
                        query += " AND UserId != @UserId";
                    }

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@Email", email.Trim());
                        if (currentUserId > 0)
                        {
                            cmd.Parameters.AddWithValue("@UserId", currentUserId);
                        }

                        con.Open();
                        int count = (int)cmd.ExecuteScalar();
                        return count > 0;
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error checking email availability: " + ex.Message, "danger");
                return true;
            }
        }

        // FIXED: Add user with proper password hashing
        protected void btnAddUser_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                try
                {
                    // Collect form data
                    string fullName = txtFullName.Text.Trim();
                    string username = txtUsername.Text.Trim();
                    string email = txtEmail.Text.Trim();
                    string userType = ddlUserType.SelectedValue;
                    string password = txtPassword.Text.Trim(); // Get the plain text password
                    DateTime dateOfBirth;

                    // Validate password is not empty
                    if (string.IsNullOrEmpty(password))
                    {
                        ShowMessage("Password is required.", "danger");
                        return;
                    }

                    if (!DateTime.TryParse(txtDateOfBirth.Text, out dateOfBirth))
                    {
                        ShowMessage("Invalid Date of Birth format.", "danger");
                        return;
                    }

                    // Enhanced validation - Check if username already exists
                    if (IsUsernameExistsForOtherUsers(username))
                    {
                        ShowMessage("Username '" + username + "' is already taken. Please choose a different username.", "danger");
                        return;
                    }

                    // Enhanced validation - Check if email already exists
                    if (IsEmailExistsForOtherUsers(email))
                    {
                        ShowMessage("Email '" + email + "' is already registered. Please use a different email address.", "danger");
                        return;
                    }

                    // FIXED: Hash the password before storing
                    string hashedPassword = HashPassword(password);

                    using (SqlConnection con = new SqlConnection(connectionString))
                    {
                        con.Open();

                        string insertQuery = @"INSERT INTO [dbo].[UserTable] 
                                             ([FullName], [Username], [Email], [Password], [UserType], [DateOfBirth])
                                             VALUES 
                                             (@FullName, @Username, @Email, @Password, @UserType, @DateOfBirth)";

                        using (SqlCommand cmd = new SqlCommand(insertQuery, con))
                        {
                            cmd.Parameters.AddWithValue("@FullName", fullName);
                            cmd.Parameters.AddWithValue("@Username", username);
                            cmd.Parameters.AddWithValue("@Email", email);
                            cmd.Parameters.AddWithValue("@Password", hashedPassword); // Store hashed password
                            cmd.Parameters.AddWithValue("@UserType", userType);
                            cmd.Parameters.AddWithValue("@DateOfBirth", dateOfBirth);

                            int rowsAffected = cmd.ExecuteNonQuery();

                            if (rowsAffected > 0)
                            {
                                ClearAddUserForm();
                                LoadUsers(ddlRoleFilter.SelectedValue, txtSearch.Text.Trim());
                                ShowMessage("User '" + username + "' added successfully!", "success");
                                ScriptManager.RegisterStartupScript(this, GetType(), "hideModals", "hideModals();", true);
                            }
                            else
                            {
                                ShowMessage("Failed to add user. Please try again.", "danger");
                            }
                        }
                    }
                }
                catch (SqlException ex)
                {
                    string errorMessage = "Database error: ";
                    switch (ex.Number)
                    {
                        case 2:
                            errorMessage += "Cannot connect to database. Please check if SQL Server is running.";
                            break;
                        case 208:
                            errorMessage += "Table 'UserTable' does not exist in the database.";
                            break;
                        case 2627:
                        case 2601:
                            errorMessage += "Username or Email already exists. Please use different values.";
                            break;
                        default:
                            errorMessage += ex.Message;
                            break;
                    }
                    ShowMessage(errorMessage, "danger");
                }
                catch (Exception ex)
                {
                    ShowMessage("Error adding user: " + ex.Message, "danger");
                }
            }
        }

        private void LoadUserForEdit(int userId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    string query = "SELECT * FROM [dbo].[UserTable] WHERE UserId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        con.Open();

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                hfEditUserId.Value = reader["UserId"].ToString();
                                txtEditFullName.Text = reader["FullName"].ToString();
                                lblEditUsername.Text = reader["Username"].ToString();
                                txtEditEmail.Text = reader["Email"].ToString();
                                ddlEditUserType.SelectedValue = reader["UserType"].ToString();

                                if (reader["DateOfBirth"] != DBNull.Value)
                                {
                                    txtEditDateOfBirth.Text = Convert.ToDateTime(reader["DateOfBirth"]).ToString("yyyy-MM-dd");
                                }

                                // Load profile picture
                                string profilePicture = reader["ProfilePicture"]?.ToString();
                                if (!string.IsNullOrEmpty(profilePicture))
                                {
                                    imgEditProfilePicture.ImageUrl = profilePicture;
                                    btnDeleteProfilePicture.Visible = true;
                                }
                                else
                                {
                                    imgEditProfilePicture.ImageUrl = "https://via.placeholder.com/150";
                                    btnDeleteProfilePicture.Visible = false;
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading user for edit: " + ex.Message, "danger");
            }
        }

        // FIXED: Enhanced update method with proper password handling and error checking
        protected void btnUpdateUser_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                try
                {
                    // Validate hidden field has value
                    if (string.IsNullOrEmpty(hfEditUserId.Value))
                    {
                        ShowMessage("Error: User ID is missing. Please reload the page and try again.", "danger");
                        return;
                    }

                    int userId;
                    if (!int.TryParse(hfEditUserId.Value, out userId))
                    {
                        ShowMessage("Error: Invalid User ID format.", "danger");
                        return;
                    }

                    string fullName = txtEditFullName.Text.Trim();
                    string email = txtEditEmail.Text.Trim();
                    string userType = ddlEditUserType.SelectedValue;
                    DateTime dateOfBirth;

                    // Validate required fields
                    if (string.IsNullOrEmpty(fullName))
                    {
                        ShowMessage("Full Name is required.", "danger");
                        return;
                    }

                    if (string.IsNullOrEmpty(email))
                    {
                        ShowMessage("Email is required.", "danger");
                        return;
                    }

                    if (string.IsNullOrEmpty(userType))
                    {
                        ShowMessage("User Type is required.", "danger");
                        return;
                    }

                    // Debug logging
                    System.Diagnostics.Debug.WriteLine($"Updating User ID: {userId}");
                    System.Diagnostics.Debug.WriteLine($"Full Name: '{fullName}'");
                    System.Diagnostics.Debug.WriteLine($"Email: '{email}'");
                    System.Diagnostics.Debug.WriteLine($"User Type: '{userType}'");
                    System.Diagnostics.Debug.WriteLine($"Date of Birth Text: '{txtEditDateOfBirth.Text}'");

                    if (!DateTime.TryParse(txtEditDateOfBirth.Text, out dateOfBirth))
                    {
                        ShowMessage("Invalid Date of Birth format.", "danger");
                        return;
                    }

                    // Check if email is being changed to one that already exists
                    if (IsEmailExistsForOtherUsers(email, userId))
                    {
                        ShowMessage("Email '" + email + "' is already registered to another user. Please use a different email address.", "danger");
                        return;
                    }

                    using (SqlConnection con = new SqlConnection(connectionString))
                    {
                        con.Open();

                        // First, verify the user exists
                        string checkQuery = "SELECT COUNT(*) FROM [dbo].[UserTable] WHERE UserId = @UserId";
                        using (SqlCommand checkCmd = new SqlCommand(checkQuery, con))
                        {
                            checkCmd.Parameters.AddWithValue("@UserId", userId);
                            int userExists = (int)checkCmd.ExecuteScalar();

                            if (userExists == 0)
                            {
                                ShowMessage("Error: User with ID " + userId + " does not exist in the database.", "danger");
                                return;
                            }
                        }

                        string updateQuery;
                        bool updatePassword = !string.IsNullOrEmpty(txtEditPassword.Text.Trim());

                        // Build the update query dynamically
                        if (updatePassword)
                        {
                            // FIXED: Hash the new password
                            string hashedPassword = HashPassword(txtEditPassword.Text.Trim());

                            updateQuery = @"UPDATE [dbo].[UserTable] SET 
                                          FullName = @FullName, 
                                          Email = @Email, 
                                          Password = @Password, 
                                          UserType = @UserType, 
                                          DateOfBirth = @DateOfBirth 
                                          WHERE UserId = @UserId";

                            using (SqlCommand cmd = new SqlCommand(updateQuery, con))
                            {
                                cmd.Parameters.AddWithValue("@FullName", fullName);
                                cmd.Parameters.AddWithValue("@Email", email);
                                cmd.Parameters.AddWithValue("@Password", hashedPassword); // Use hashed password
                                cmd.Parameters.AddWithValue("@UserType", userType);
                                cmd.Parameters.AddWithValue("@DateOfBirth", dateOfBirth);
                                cmd.Parameters.AddWithValue("@UserId", userId);

                                int rowsAffected = cmd.ExecuteNonQuery();
                                System.Diagnostics.Debug.WriteLine($"Rows Affected: {rowsAffected}");

                                if (rowsAffected > 0)
                                {
                                    LoadUsers(ddlRoleFilter.SelectedValue, txtSearch.Text.Trim());
                                    ShowMessage("User updated successfully (including password)!", "success");
                                    ScriptManager.RegisterStartupScript(this, GetType(), "hideModals", "hideModals();", true);
                                }
                                else
                                {
                                    ShowMessage("Failed to update user. No changes were made.", "danger");
                                }
                            }
                        }
                        else
                        {
                            // Update without password change
                            updateQuery = @"UPDATE [dbo].[UserTable] SET 
                                          FullName = @FullName, 
                                          Email = @Email, 
                                          UserType = @UserType, 
                                          DateOfBirth = @DateOfBirth 
                                          WHERE UserId = @UserId";

                            using (SqlCommand cmd = new SqlCommand(updateQuery, con))
                            {
                                cmd.Parameters.AddWithValue("@FullName", fullName);
                                cmd.Parameters.AddWithValue("@Email", email);
                                cmd.Parameters.AddWithValue("@UserType", userType);
                                cmd.Parameters.AddWithValue("@DateOfBirth", dateOfBirth);
                                cmd.Parameters.AddWithValue("@UserId", userId);

                                // Debug parameter values
                                foreach (SqlParameter param in cmd.Parameters)
                                {
                                    System.Diagnostics.Debug.WriteLine($"Parameter {param.ParameterName}: '{param.Value}'");
                                }

                                int rowsAffected = cmd.ExecuteNonQuery();
                                System.Diagnostics.Debug.WriteLine($"Rows Affected: {rowsAffected}");

                                if (rowsAffected > 0)
                                {
                                    LoadUsers(ddlRoleFilter.SelectedValue, txtSearch.Text.Trim());
                                    ShowMessage("User updated successfully!", "success");
                                    ScriptManager.RegisterStartupScript(this, GetType(), "hideModals", "hideModals();", true);
                                }
                                else
                                {
                                    ShowMessage("Failed to update user. No changes were made.", "danger");
                                }
                            }
                        }
                    }
                }
                catch (SqlException ex)
                {
                    string errorMessage = "Database error: ";
                    System.Diagnostics.Debug.WriteLine($"SQL Exception: {ex.Message}");
                    System.Diagnostics.Debug.WriteLine($"SQL Exception Number: {ex.Number}");

                    switch (ex.Number)
                    {
                        case 2627:
                        case 2601:
                            errorMessage += "Email already exists for another user. Please use different values.";
                            break;
                        default:
                            errorMessage += ex.Message;
                            break;
                    }
                    ShowMessage(errorMessage, "danger");
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"General Exception: {ex.Message}");
                    System.Diagnostics.Debug.WriteLine($"Stack Trace: {ex.StackTrace}");
                    ShowMessage("Error updating user: " + ex.Message, "danger");
                }
            }
            else
            {
                ShowMessage("Please fix validation errors before updating.", "danger");

                // Debug validation errors
                foreach (IValidator validator in Page.Validators)
                {
                    if (!validator.IsValid)
                    {
                        System.Diagnostics.Debug.WriteLine($"Validation Error: {validator.ErrorMessage}");
                    }
                }
            }
        }

        protected void btnUploadProfilePicture_Click(object sender, EventArgs e)
        {
            if (fileEditProfilePicture.HasFile)
            {
                try
                {
                    // Check file size (2MB max)
                    if (fileEditProfilePicture.PostedFile.ContentLength > 2 * 1024 * 1024)
                    {
                        ShowMessage("File is too large. Maximum size is 2MB.", "danger");
                        return;
                    }

                    // Check file type
                    string fileExt = Path.GetExtension(fileEditProfilePicture.FileName).ToLower();
                    if (fileExt != ".jpg" && fileExt != ".jpeg" && fileExt != ".png")
                    {
                        ShowMessage("Only JPG and PNG files are allowed.", "danger");
                        return;
                    }

                    // Create uploads directory if it doesn't exist
                    string uploadFolder = Server.MapPath("~/uploads/profiles/");
                    if (!Directory.Exists(uploadFolder))
                    {
                        Directory.CreateDirectory(uploadFolder);
                    }

                    // Get the user ID from hidden field
                    int userId = Convert.ToInt32(hfEditUserId.Value);

                    // Get user details
                    string username = "";
                    string oldProfilePicture = "";
                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        SqlCommand cmd = new SqlCommand("SELECT Username, ProfilePicture FROM [dbo].[UserTable] WHERE UserId = @UserId", conn);
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        conn.Open();
                        SqlDataReader reader = cmd.ExecuteReader();
                        if (reader.Read())
                        {
                            username = reader["Username"].ToString();
                            oldProfilePicture = reader["ProfilePicture"]?.ToString();
                        }
                        reader.Close();
                    }

                    // Generate unique filename using username
                    string fileName = "profile_" + username + "_" + Guid.NewGuid().ToString() + fileExt;
                    string filePath = Path.Combine(uploadFolder, fileName);

                    // Save the file
                    fileEditProfilePicture.SaveAs(filePath);

                    // Update database with profile picture path
                    string relativePath = "~/uploads/profiles/" + fileName;
                    using (SqlConnection conn = new SqlConnection(connectionString))
                    {
                        SqlCommand cmd = new SqlCommand("UPDATE [dbo].[UserTable] SET ProfilePicture = @ProfilePicture WHERE UserId = @UserId", conn);
                        cmd.Parameters.AddWithValue("@ProfilePicture", relativePath);
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        conn.Open();
                        int result = cmd.ExecuteNonQuery();

                        if (result > 0)
                        {
                            // Update image on modal
                            imgEditProfilePicture.ImageUrl = relativePath;
                            btnDeleteProfilePicture.Visible = true;
                            ShowMessage("Profile picture updated successfully!", "success");

                            // Delete old profile picture file if it exists
                            if (!string.IsNullOrEmpty(oldProfilePicture))
                            {
                                string oldFilePath = Server.MapPath(oldProfilePicture);
                                if (File.Exists(oldFilePath))
                                {
                                    File.Delete(oldFilePath);
                                }
                            }

                            // Refresh the user list to show updated profile picture
                            LoadUsers(ddlRoleFilter.SelectedValue, txtSearch.Text.Trim());
                        }
                        else
                        {
                            ShowMessage("Failed to update profile picture in database.", "danger");
                        }
                    }
                }
                catch (Exception ex)
                {
                    ShowMessage("Error uploading profile picture: " + ex.Message, "danger");
                }
            }
            else
            {
                ShowMessage("Please select a file to upload.", "danger");
            }
        }

        protected void btnDeleteProfilePicture_Click(object sender, EventArgs e)
        {
            try
            {
                int userId = Convert.ToInt32(hfEditUserId.Value);
                string profilePicturePath = "";

                // Get current profile picture path
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("SELECT ProfilePicture FROM [dbo].[UserTable] WHERE UserId = @UserId", conn);
                    cmd.Parameters.AddWithValue("@UserId", userId);
                    conn.Open();
                    var result = cmd.ExecuteScalar();
                    if (result != null)
                    {
                        profilePicturePath = result.ToString();
                    }
                }

                // Update database to remove profile picture
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "UPDATE [dbo].[UserTable] SET ProfilePicture = NULL WHERE UserId = @UserId";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@UserId", userId);
                    conn.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        // Update UI
                        imgEditProfilePicture.ImageUrl = "https://via.placeholder.com/150";
                        btnDeleteProfilePicture.Visible = false;
                        ShowMessage("Profile picture deleted successfully!", "success");

                        // Delete physical file
                        if (!string.IsNullOrEmpty(profilePicturePath))
                        {
                            string filePath = Server.MapPath(profilePicturePath);
                            if (File.Exists(filePath))
                            {
                                File.Delete(filePath);
                            }
                        }

                        // Refresh the user list
                        LoadUsers(ddlRoleFilter.SelectedValue, txtSearch.Text.Trim());
                    }
                    else
                    {
                        ShowMessage("Failed to delete profile picture.", "danger");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting profile picture: " + ex.Message, "danger");
            }
        }

        private void DeleteUser(int userId)
        {
            try
            {
                string deletedUsername = "";
                string profilePicturePath = "";

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    // First get the username and profile picture for cleanup
                    string getUserQuery = "SELECT Username, ProfilePicture FROM [dbo].[UserTable] WHERE UserId = @UserId";

                    using (SqlCommand getUserCmd = new SqlCommand(getUserQuery, con))
                    {
                        getUserCmd.Parameters.AddWithValue("@UserId", userId);
                        con.Open();
                        using (SqlDataReader reader = getUserCmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                deletedUsername = reader["Username"].ToString();
                                profilePicturePath = reader["ProfilePicture"]?.ToString();
                            }
                        }
                    }

                    // Check for foreign key dependencies before attempting deletion
                    string dependencyMessage;
                    if (HasUserDependencies(userId, out dependencyMessage))
                    {
                        ShowMessage(dependencyMessage, "warning");
                        return;
                    }

                    // Attempt to delete the user
                    string deleteQuery = "DELETE FROM [dbo].[UserTable] WHERE UserId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(deleteQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);

                        int rowsAffected = cmd.ExecuteNonQuery();

                        if (rowsAffected > 0)
                        {
                            // Delete profile picture file if it exists
                            if (!string.IsNullOrEmpty(profilePicturePath))
                            {
                                string filePath = Server.MapPath(profilePicturePath);
                                if (File.Exists(filePath))
                                {
                                    try
                                    {
                                        File.Delete(filePath);
                                    }
                                    catch (Exception fileEx)
                                    {
                                        // Log file deletion error but don't fail the user deletion
                                        System.Diagnostics.Debug.WriteLine($"Failed to delete profile picture file: {fileEx.Message}");
                                    }
                                }
                            }

                            LoadUsers(ddlRoleFilter.SelectedValue, txtSearch.Text.Trim());
                            ShowMessage("User '" + deletedUsername + "' deleted successfully!", "success");
                        }
                        else
                        {
                            ShowMessage("Failed to delete user. User may not exist.", "danger");
                        }
                    }
                }
            }
            catch (SqlException sqlEx)
            {
                string errorMessage = "";

                // Handle specific SQL Server foreign key constraint errors
                switch (sqlEx.Number)
                {
                    case 547: // Foreign key constraint violation
                        errorMessage = "Cannot delete this account because it is currently in use. The account has associated records in courses, forums, quizzes, or other system components. Please transfer or remove these dependencies before deleting the account.";
                        break;
                    case 2: // Cannot connect to database
                        errorMessage = "Cannot connect to database. Please check if SQL Server is running.";
                        break;
                    case 208: // Invalid object name
                        errorMessage = "Database table not found. Please contact system administrator.";
                        break;
                    default:
                        errorMessage = "Database error occurred while deleting user: " + sqlEx.Message;
                        break;
                }

                ShowMessage(errorMessage, "warning");
                System.Diagnostics.Debug.WriteLine($"SQL Error deleting user {userId}: {sqlEx.Message}");
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting user: " + ex.Message, "danger");
                System.Diagnostics.Debug.WriteLine($"General error deleting user {userId}: {ex.Message}");
            }
        }

        private void ShowMessage(string message, string type)
        {
            string alertClass = "";
            switch (type.ToLower())
            {
                case "success":
                    alertClass = "alert-success";
                    break;
                case "warning":
                    alertClass = "alert-warning";
                    break;
                case "danger":
                    alertClass = "alert-danger";
                    break;
                default:
                    alertClass = "alert-info";
                    break;
            }

            ScriptManager.RegisterStartupScript(this, GetType(), "showAlert",
                $"setTimeout(function() {{ " +
                $"var alertDiv = document.createElement('div'); " +
                $"alertDiv.className = 'alert {alertClass} alert-dismissible fade show position-fixed'; " +
                $"alertDiv.style.top = '20px'; alertDiv.style.right = '20px'; alertDiv.style.zIndex = '9999'; " +
                $"alertDiv.style.maxWidth = '400px'; alertDiv.style.wordWrap = 'break-word'; " +
                $"alertDiv.innerHTML = '{message.Replace("'", "\\'")} <button type=\"button\" class=\"btn-close\" data-bs-dismiss=\"alert\"></button>'; " +
                $"document.body.appendChild(alertDiv); " +
                $"setTimeout(function() {{ if(alertDiv.parentNode) alertDiv.parentNode.removeChild(alertDiv); }}, 8000); " +
                $"}}, 100);", true);
        }

        private void ShowError(string message)
        {
            ShowMessage(message, "danger");
        }

        private void ShowSuccess(string message)
        {
            ShowMessage(message, "success");
        }

        private void ShowWarning(string message)
        {
            ShowMessage(message, "warning");
        }

        private void ClearAddUserForm()
        {
            txtFullName.Text = "";
            txtUsername.Text = "";
            txtEmail.Text = "";
            txtPassword.Text = "";
            ddlUserType.SelectedValue = "";
            txtDateOfBirth.Text = "";
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            // Clear all session variables
            Session.Clear();
            Session.Abandon();

            // Optional: Clear any authentication cookies if you're using them
            if (Request.Cookies["AuthToken"] != null)
            {
                HttpCookie cookie = new HttpCookie("AuthToken");
                cookie.Expires = DateTime.Now.AddDays(-1);
                Response.Cookies.Add(cookie);
            }

            Response.Redirect("Admin - Login.aspx");
        }
    }
}