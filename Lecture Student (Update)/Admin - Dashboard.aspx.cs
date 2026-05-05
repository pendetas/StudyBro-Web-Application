using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Runtime.Remoting.Messaging;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;

namespace Lecture_Student_Update
{
    public partial class Admin___Dashboard : System.Web.UI.Page
    {
        // Use the same connection string as your Login page
        private string connStr = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

        private void LoadUserProfile()
        {
            try
            {
                // Get the current user's ID from session
                string currentUserId = Session["UserID"]?.ToString() ?? Session["UserId"]?.ToString();

                if (!string.IsNullOrEmpty(currentUserId))
                {
                    using (SqlConnection con = new SqlConnection(connStr)) // Fixed: Use connStr instead of connectionString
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
                                    HtmlGenericControl profileImageDiv = FindControlRecursive(this, "profileImageDiv") as HtmlGenericControl;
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

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Check if user is authenticated and is admin
                if (Session["UserType"] == null ||
                    Session["UserId"] == null ||
                    Session["UserType"].ToString().ToLower() != "admin")
                {
                    // Clear session to prevent any issues
                    Session.Clear();
                    Session.Abandon();

                    // Redirect to login page
                    if (!Response.IsRequestBeingRedirected)
                    {
                        Response.Redirect("~/Admin - Login.aspx", false);
                        Context.ApplicationInstance.CompleteRequest();
                    }
                    return;
                }

                try
                {
                    // Load user profile first to populate sidebar
                    LoadUserProfile();

                    // Then load dashboard data
                    LoadUserStatistics();
                    LoadUsersGrid();
                }
                catch (Exception ex)
                {
                    ShowMessage("Error loading dashboard data: " + ex.Message, "error");
                }
            }
        }

        private void LoadUserStatistics()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();

                    // Get total users count
                    string totalUsersQuery = "SELECT COUNT(*) FROM [dbo].[UserTable]";
                    using (SqlCommand cmd = new SqlCommand(totalUsersQuery, conn))
                    {
                        object result = cmd.ExecuteScalar();
                        lblTotalUsers.Text = result?.ToString() ?? "0";
                    }

                    // Get students count
                    string studentsQuery = "SELECT COUNT(*) FROM [dbo].[UserTable] WHERE [UserType] = 'Student'";
                    using (SqlCommand cmd = new SqlCommand(studentsQuery, conn))
                    {
                        object result = cmd.ExecuteScalar();
                        lblTotalStudents.Text = result?.ToString() ?? "0";
                    }

                    // Get lecturers count
                    string lecturersQuery = "SELECT COUNT(*) FROM [dbo].[UserTable] WHERE [UserType] = 'Lecturer'";
                    using (SqlCommand cmd = new SqlCommand(lecturersQuery, conn))
                    {
                        object result = cmd.ExecuteScalar();
                        lblTotalLecturers.Text = result?.ToString() ?? "0";
                    }

                    // Get admins count
                    string adminsQuery = "SELECT COUNT(*) FROM [dbo].[UserTable] WHERE [UserType] = 'Admin'";
                    using (SqlCommand cmd = new SqlCommand(adminsQuery, conn))
                    {
                        object result = cmd.ExecuteScalar();
                        lblTotalAdmins.Text = result?.ToString() ?? "0";
                    }
                }
            }
            catch (SqlException sqlEx)
            {
                ShowMessage("Database error loading statistics: " + sqlEx.Message, "error");
                // Set default values when database is unavailable
                lblTotalUsers.Text = "0";
                lblTotalStudents.Text = "0";
                lblTotalLecturers.Text = "0";
                lblTotalAdmins.Text = "0";
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading statistics: " + ex.Message, "error");
            }
        }

        private void LoadUsersGrid(string searchTerm = "")
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string query = @"
                        SELECT [UserId], [FullName], [Username], [Email], [UserType], 
                               [DateOfBirth], [ProfilePicture]
                        FROM [dbo].[UserTable]
                        WHERE (@SearchTerm = '' OR 
                               [FullName] LIKE '%' + @SearchTerm + '%' OR 
                               [Username] LIKE '%' + @SearchTerm + '%' OR 
                               [Email] LIKE '%' + @SearchTerm + '%')
                        ORDER BY [UserId]";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@SearchTerm", searchTerm ?? "");

                        SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                        DataTable dt = new DataTable();
                        adapter.Fill(dt);

                        gvUsers.DataSource = dt;
                        gvUsers.DataBind();
                    }
                }
            }
            catch (SqlException sqlEx)
            {
                ShowMessage("Database error loading users: " + sqlEx.Message, "error");
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading users: " + ex.Message, "error");
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string searchTerm = txtSearch.Text.Trim();
            LoadUsersGrid(searchTerm);
        }

        protected void btnRefresh_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            LoadUsersGrid();
            LoadUserStatistics();
            LoadUserProfile(); // Refresh user profile as well
            ShowMessage("Data refreshed successfully.", "success");
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                int userId = Convert.ToInt32(e.CommandArgument);

                if (e.CommandName == "EditRole")
                {
                    ShowRoleEditPanel(userId);
                }
                else if (e.CommandName == "DeleteUser")
                {
                    DeleteUser(userId);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error processing command: " + ex.Message, "error");
            }
        }

        protected void gvUsers_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                try
                {
                    string currentUserType = DataBinder.Eval(e.Row.DataItem, "UserType")?.ToString() ?? "";
                    int currentUserId = Convert.ToInt32(DataBinder.Eval(e.Row.DataItem, "UserId"));
                    int loggedInUserId = Session["UserId"] != null ? Convert.ToInt32(Session["UserId"]) : 0;

                    Button btnDelete = (Button)e.Row.FindControl("btnDeleteUser");

                    if (btnDelete != null)
                    {
                        if (currentUserType.ToLower() == "admin" || currentUserId == loggedInUserId)
                        {
                            btnDelete.Enabled = false;
                            btnDelete.CssClass += " disabled";
                            btnDelete.ToolTip = currentUserId == loggedInUserId ?
                                "Cannot delete your own account" : "Cannot delete admin accounts";
                        }
                    }
                }
                catch (Exception ex)
                {
                    ShowMessage("Error in row data binding: " + ex.Message, "error");
                }
            }
        }

        private void ShowRoleEditPanel(int userId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string query = "SELECT [FullName], [UserType] FROM [dbo].[UserTable] WHERE [UserId] = @UserId";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                lblEditUserName.Text = reader["FullName"]?.ToString() ?? "";
                                lblCurrentRole.Text = reader["UserType"]?.ToString() ?? "";
                                ddlNewRole.SelectedValue = reader["UserType"]?.ToString() ?? "Student";
                                hfEditUserID.Value = userId.ToString();

                                pnlRoleEdit.Visible = true;
                            }
                            else
                            {
                                ShowMessage("User not found.", "error");
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading user details: " + ex.Message, "error");
            }
        }

        protected void btnSaveRole_Click(object sender, EventArgs e)
        {
            try
            {
                int userId = Convert.ToInt32(hfEditUserID.Value);
                string newRole = ddlNewRole.SelectedValue;

                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();
                    string query = "UPDATE [dbo].[UserTable] SET [UserType] = @UserType WHERE [UserId] = @UserId";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserType", newRole);
                        cmd.Parameters.AddWithValue("@UserId", userId);

                        int rowsAffected = cmd.ExecuteNonQuery();

                        if (rowsAffected > 0)
                        {
                            ShowMessage("User role updated successfully.", "success");
                            pnlRoleEdit.Visible = false;
                            LoadUsersGrid();
                            LoadUserStatistics();
                        }
                        else
                        {
                            ShowMessage("Failed to update user role.", "error");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error updating user role: " + ex.Message, "error");
            }
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            pnlRoleEdit.Visible = false;
        }

        private void DeleteUser(int userId)
        {
            try
            {
                int loggedInUserId = Session["UserId"] != null ? Convert.ToInt32(Session["UserId"]) : 0;
                if (userId == loggedInUserId)
                {
                    ShowMessage("Cannot delete your own account.", "error");
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();

                    string checkRoleQuery = "SELECT [UserType] FROM [dbo].[UserTable] WHERE [UserId] = @UserId";
                    using (SqlCommand checkCmd = new SqlCommand(checkRoleQuery, conn))
                    {
                        checkCmd.Parameters.AddWithValue("@UserId", userId);
                        string userType = checkCmd.ExecuteScalar()?.ToString();

                        if (userType?.ToLower() == "admin")
                        {
                            ShowMessage("Cannot delete admin accounts.", "error");
                            return;
                        }
                    }

                    string deleteQuery = "DELETE FROM [dbo].[UserTable] WHERE [UserId] = @UserId";
                    using (SqlCommand cmd = new SqlCommand(deleteQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);

                        int rowsAffected = cmd.ExecuteNonQuery();

                        if (rowsAffected > 0)
                        {
                            ShowMessage("User deleted successfully.", "success");
                            LoadUsersGrid();
                            LoadUserStatistics();
                        }
                        else
                        {
                            ShowMessage("Failed to delete user.", "error");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting user: " + ex.Message, "error");
            }
        }

        protected void btnAccountManagement_Click(object sender, EventArgs e)
        {
            try
            {
                Response.Redirect("~/AccountManagement.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                ShowMessage("Error navigating to Account Management: " + ex.Message, "error");
            }
        }

        protected void btnCustomizeProfile_Click(object sender, EventArgs e)
        {
            try
            {
                Response.Redirect("~/CustomizeProfile.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                ShowMessage("Error navigating to Customize Profile: " + ex.Message, "error");
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            try
            {
                Session.Clear();
                Session.Abandon();
                Response.Redirect("~/Admin - Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                Session.Clear();
                Response.Redirect("~/Admin - Login.aspx", false);
            }
        }

        private void ShowMessage(string message, string type)
        {
            string cssClass = "";
            switch (type.ToLower())
            {
                case "success":
                    cssClass = "message success";
                    break;
                case "error":
                    cssClass = "message error";
                    break;
                case "info":
                default:
                    cssClass = "message info";
                    break;
            }

            litMessage.Text = $"<div class='{cssClass}'>{message}</div>";
        }
    }
}