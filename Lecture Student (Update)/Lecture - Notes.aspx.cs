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
    public partial class Lecture___Notes : System.Web.UI.Page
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
                // Load user data (username and profile picture)
                LoadUserData();
                // Load lecturer notes
                LoadNotes();
            }
        }

        private void LoadUserData()
        {
            string username = Session["username"].ToString();

            // Set username in sidebar immediately - no database reading for name
            lblUserName.Text = username;
            System.Diagnostics.Debug.WriteLine("Showing username in sidebar: " + username);

            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();

                    // Only get UserId and ProfilePicture - don't read any name fields
                    string query = "SELECT UserId, ProfilePicture FROM UserTable WHERE username = @username";
                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@username", username);

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                // Get lecturer ID for notes functionality
                                Session["lecturerId"] = reader["UserId"].ToString();
                                System.Diagnostics.Debug.WriteLine("Lecturer ID found: " + reader["UserId"].ToString());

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
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading user data: " + ex.Message, true);
                System.Diagnostics.Debug.WriteLine("Error loading profile data: " + ex.Message);
                // Username is already set above, so no need to set it again
            }
        }

        /// <summary>
        /// Sets the profile picture or shows default icon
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
                    // User has a profile picture - show image, hide default icon
                    imgProfilePic.ImageUrl = profilePicturePath;
                    imgProfilePic.Visible = true;

                    // Add CSS class to profile container to hide default icon
                    profileImageContainer.Attributes["class"] = "profile-image has-image";

                    System.Diagnostics.Debug.WriteLine("Profile picture set: " + profilePicturePath);
                }
                else
                {
                    // No profile picture - show default icon, hide image
                    imgProfilePic.Visible = false;
                    imgProfilePic.ImageUrl = ""; // Clear any existing URL

                    // Remove has-image class to show default icon
                    profileImageContainer.Attributes["class"] = "profile-image";

                    System.Diagnostics.Debug.WriteLine("Using default profile icon");
                }
            }
            catch (Exception ex)
            {
                // If there's any error, fall back to default icon
                imgProfilePic.Visible = false;
                imgProfilePic.ImageUrl = "";
                profileImageContainer.Attributes["class"] = "profile-image";

                System.Diagnostics.Debug.WriteLine("Error setting profile picture, using default: " + ex.Message);
            }
        }

        private void LoadNotes()
        {
            try
            {
                if (Session["lecturerId"] == null)
                {
                    ShowMessage("Lecturer ID not found. Please login again.", true);
                    return;
                }

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();
                    string query = @"SELECT id, noteTitle, noteContent, dateCreated 
                                   FROM LecturerNotes 
                                   WHERE lecturerId = @lecturerId 
                                   ORDER BY dateCreated DESC";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@lecturerId", Session["lecturerId"].ToString());

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            System.Data.DataTable dt = new System.Data.DataTable();
                            dt.Load(reader);

                            if (dt.Rows.Count > 0)
                            {
                                rptNotes.DataSource = dt;
                                rptNotes.DataBind();
                                pnlNoNotes.Visible = false;
                            }
                            else
                            {
                                rptNotes.DataSource = null;
                                rptNotes.DataBind();
                                pnlNoNotes.Visible = true;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading notes: " + ex.Message, true);
            }
        }

        protected void btnSaveNote_Click(object sender, EventArgs e)
        {
            try
            {
                // Validate input
                if (string.IsNullOrWhiteSpace(txtNoteTitle.Text))
                {
                    ShowMessage("Please enter a note title.", true);
                    return;
                }

                if (Session["lecturerId"] == null)
                {
                    ShowMessage("Lecturer ID not found. Please login again.", true);
                    return;
                }

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();
                    string query;

                    if (hdnEditingNoteId.Value == "0") // Adding new note
                    {
                        query = @"INSERT INTO LecturerNotes (lecturerId, noteTitle, noteContent, dateCreated)
                                VALUES (@lecturerId, @noteTitle, @noteContent, GETDATE())";
                    }
                    else // Updating existing note
                    {
                        query = @"UPDATE LecturerNotes 
                                SET noteTitle = @noteTitle, noteContent = @noteContent
                                WHERE id = @noteId AND lecturerId = @lecturerId";
                    }

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@lecturerId", Session["lecturerId"].ToString());
                        cmd.Parameters.AddWithValue("@noteTitle", txtNoteTitle.Text.Trim());
                        cmd.Parameters.AddWithValue("@noteContent", txtNoteContent.Text.Trim());

                        if (hdnEditingNoteId.Value != "0")
                        {
                            cmd.Parameters.AddWithValue("@noteId", hdnEditingNoteId.Value);
                        }

                        int result = cmd.ExecuteNonQuery();

                        if (result > 0)
                        {
                            string message = hdnEditingNoteId.Value == "0" ? "Note added successfully!" : "Note updated successfully!";
                            ShowMessage(message, false);
                            ClearForm();
                            LoadNotes();
                        }
                        else
                        {
                            ShowMessage("Error saving note. Please try again.", true);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error saving note: " + ex.Message, true);
            }
        }

        protected void NoteCommand_Click(object sender, System.Web.UI.WebControls.CommandEventArgs e)
        {
            int noteId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "Edit")
            {
                LoadNoteForEdit(noteId);
            }
            else if (e.CommandName == "Delete")
            {
                DeleteNote(noteId);
            }
        }

        private void LoadNoteForEdit(int noteId)
        {
            try
            {
                if (Session["lecturerId"] == null)
                {
                    ShowMessage("Lecturer ID not found. Please login again.", true);
                    return;
                }

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();
                    string query = @"SELECT noteTitle, noteContent 
                                   FROM LecturerNotes 
                                   WHERE id = @noteId AND lecturerId = @lecturerId";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@noteId", noteId);
                        cmd.Parameters.AddWithValue("@lecturerId", Session["lecturerId"].ToString());

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                txtNoteTitle.Text = reader["noteTitle"].ToString();
                                txtNoteContent.Text = reader["noteContent"].ToString();

                                // Switch to edit mode
                                hdnEditingNoteId.Value = noteId.ToString();
                                lblFormTitle.Text = "Edit Note";
                                btnSaveNote.Text = "Update Note";
                                btnCancelEdit.Visible = true;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading note for edit: " + ex.Message, true);
            }
        }

        private void DeleteNote(int noteId)
        {
            try
            {
                if (Session["lecturerId"] == null)
                {
                    ShowMessage("Lecturer ID not found. Please login again.", true);
                    return;
                }

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    con.Open();
                    string query = "DELETE FROM LecturerNotes WHERE id = @noteId AND lecturerId = @lecturerId";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@noteId", noteId);
                        cmd.Parameters.AddWithValue("@lecturerId", Session["lecturerId"].ToString());

                        int result = cmd.ExecuteNonQuery();

                        if (result > 0)
                        {
                            ShowMessage("Note deleted successfully!", false);
                            LoadNotes();
                        }
                        else
                        {
                            ShowMessage("Error deleting note. Please try again.", true);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting note: " + ex.Message, true);
            }
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        private void ClearForm()
        {
            txtNoteTitle.Text = "";
            txtNoteContent.Text = "";
            hdnEditingNoteId.Value = "0";
            lblFormTitle.Text = "Add New Note";
            btnSaveNote.Text = "Add Note";
            btnCancelEdit.Visible = false;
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