using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Lecture___Students
{
	public partial class Lecture___Settings : System.Web.UI.Page
	{
        string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;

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
                // Load user data (standardized like other pages)
                LoadUserData();
            }
        }

        private void LoadUserData()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();

                    // Get user's basic information including profile picture
                    string query = "SELECT fullName, username, email, profilePicture FROM UserTable WHERE username = @username";
                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@username", Session["username"].ToString());

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // Set sidebar user info
                                lblUserName.Text = reader["username"].ToString();

                                // Update session if needed
                                if (Session["username"] == null)
                                {
                                    Session["username"] = reader["username"].ToString();
                                }

                                // Load profile picture
                                if (reader["profilePicture"] != DBNull.Value && !string.IsNullOrEmpty(reader["profilePicture"].ToString()))
                                {
                                    imgProfilePic.ImageUrl = reader["profilePicture"].ToString();
                                }
                                else
                                {
                                    // Default profile picture if none exists
                                    imgProfilePic.ImageUrl = "https://via.placeholder.com/150";
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading user data: " + ex.Message, true);
            }
        }

        protected void btnDeactivate_Click(object sender, EventArgs e)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();

                    using (SqlTransaction transaction = con.BeginTransaction())
                    {
                        try
                        {
                            // 1. Delete personal notes first
                            try
                            {
                                string deleteNotesQuery = "DELETE FROM LecturerNotes WHERE studentId = @studentId";
                                using (SqlCommand cmd = new SqlCommand(deleteNotesQuery, con, transaction))
                                {
                                    cmd.Parameters.AddWithValue("@studentId", Session["studentId"].ToString());
                                    cmd.ExecuteNonQuery();
                                }
                            }
                            catch { } // Ignore if table doesn't exist

                            // 2. Delete the Lecture account completely
                            string deleteStudentQuery = "DELETE FROM UserTable WHERE username = @username";
                            using (SqlCommand cmd = new SqlCommand(deleteStudentQuery, con, transaction))
                            {
                                cmd.Parameters.AddWithValue("@username", Session["username"].ToString());
                                int rowsAffected = cmd.ExecuteNonQuery();

                                if (rowsAffected == 0)
                                {
                                    throw new Exception("Account not found.");
                                }
                            }

                            transaction.Commit();

                            Session.Clear();
                            Session.Abandon();
                            Response.Redirect("Lecture - Login.aspx?deleted=true");
                        }
                        catch (Exception ex)
                        {
                            transaction.Rollback();
                            throw;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting account: " + ex.Message, true);
            }
        }
        protected void btnLogout_Click(object sender, EventArgs e)
        {
            // Clear session and redirect to login
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Lecture - Login.aspx");
        }

        // Helper method to show messages
        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Visible = true;
            lblMessage.Text = message;
            lblMessage.CssClass = isError ? "alert-message alert-error" : "alert-message alert-success";
        }
    }
}