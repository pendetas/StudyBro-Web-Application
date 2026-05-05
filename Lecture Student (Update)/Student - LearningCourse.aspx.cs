using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Linq;
using System.Web.UI.HtmlControls;

namespace Student
{
    public partial class LearningCourse : System.Web.UI.Page
    {
        string connectionString = ConfigurationManager.ConnectionStrings["StudyBro - DB"].ConnectionString;
        private int courseId;
        private int studentId;
        private int currentViewingLesson = 1;
        private int totalLessons = 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["username"] == null)
            {
                Response.Redirect("Student - Login.aspx");
                return;
            }

            // Load student data with consistent approach
            LoadStudentData();

            if (Request.QueryString["courseId"] != null && int.TryParse(Request.QueryString["courseId"], out courseId))
            {
                // Get total lessons count first
                totalLessons = GetTotalLessonsCount();

                if (Request.QueryString["lesson"] != null && int.TryParse(Request.QueryString["lesson"], out currentViewingLesson))
                {
                    // Validate lesson number
                    if (currentViewingLesson < 1) currentViewingLesson = 1;
                    if (currentViewingLesson > totalLessons) currentViewingLesson = totalLessons;
                }
                else
                {
                    currentViewingLesson = GetCurrentLessonFromProgress();
                }

                if (!IsPostBack)
                {
                    LoadCourseInfo();
                }

                LoadRequestedLesson();
                LoadStudentProgress();
                SetupLessonNavigation();
                UpdateLessonIndicator();
            }
            else
            {
                Response.Redirect("Student - Courses.aspx");
            }
        }

        private void LoadStudentData()
        {
            string username = Session["username"].ToString();

            // Set username in sidebar immediately - no database reading for name
            lblUserName.Text = username;
            System.Diagnostics.Debug.WriteLine("Showing username in sidebar: " + username);

            try
            {
                // Check if studentId is already in session
                if (Session["studentId"] != null)
                {
                    studentId = Convert.ToInt32(Session["studentId"]);
                    System.Diagnostics.Debug.WriteLine("Student ID from session: " + studentId);
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Only get UserId and ProfilePicture - don't read any name fields for consistency
                    string query = "SELECT UserId, ProfilePicture FROM UserTable WHERE username = @username";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@username", username);

                        conn.Open();
                        SqlDataReader reader = cmd.ExecuteReader();

                        if (reader.Read())
                        {
                            // Get student ID for course functionality if not in session
                            if (Session["studentId"] == null)
                            {
                                studentId = Convert.ToInt32(reader["UserId"]);
                                Session["studentId"] = studentId;
                                System.Diagnostics.Debug.WriteLine("Student ID loaded from database: " + studentId);
                            }

                            // Store user ID for forum operations (maintain compatibility)
                            if (Session["userId"] == null && reader["UserId"] != DBNull.Value)
                            {
                                Session["userId"] = reader["UserId"].ToString();
                            }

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
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading user data: " + ex.Message);
                // Username is already set above, so continue with default profile
                SetProfilePicture("");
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

        private int GetTotalLessonsCount()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT COUNT(*) FROM CourseMaterial WHERE CourseID = @CourseID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
            catch
            {
                return 0;
            }
        }

        private void UpdateLessonIndicator()
        {
            lblCurrentLesson.Text = $"Lesson {currentViewingLesson} of {totalLessons}";
        }

        private int GetCurrentLessonFromProgress()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT Progress FROM CourseEnrollment WHERE StudentID = @StudentID AND CourseID = @CourseID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    object result = cmd.ExecuteScalar();

                    if (result != null)
                    {
                        int progress = Convert.ToInt32(result);
                        return GetLessonOrderFromProgress(progress);
                    }
                }
            }
            catch { }
            return 1;
        }

        private int GetLessonOrderFromProgress(int progress)
        {
            // Calculate based on total lessons available
            if (totalLessons == 0) return 1;

            int progressPerLesson = 100 / totalLessons;
            int completedLessons = progress / progressPerLesson;

            // Return next lesson to complete (current progress + 1)
            return Math.Min(completedLessons + 1, totalLessons);
        }

        private int GetMaxUnlockedLesson(int progress)
        {
            // Calculate how many lessons are unlocked based on progress
            if (totalLessons == 0) return 1;

            int progressPerLesson = 100 / totalLessons;
            int unlockedLessons = (progress / progressPerLesson) + 1;

            return Math.Min(unlockedLessons, totalLessons);
        }

        private void SetupLessonNavigation()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT Progress FROM CourseEnrollment WHERE StudentID = @StudentID AND CourseID = @CourseID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    object result = cmd.ExecuteScalar();

                    if (result != null)
                    {
                        int progress = Convert.ToInt32(result);
                        int maxUnlocked = GetMaxUnlockedLesson(progress);

                        // Previous lesson button
                        btnPrevLesson.Enabled = currentViewingLesson > 1;
                        btnPrevLesson.Text = currentViewingLesson > 1 ? $"← Lesson {currentViewingLesson - 1}" : "← First Lesson";

                        // Next lesson button
                        btnNextLesson.Enabled = currentViewingLesson < maxUnlocked;
                        if (currentViewingLesson < totalLessons)
                        {
                            if (currentViewingLesson < maxUnlocked)
                            {
                                btnNextLesson.Text = $"Lesson {currentViewingLesson + 1} →";
                            }
                            else
                            {
                                btnNextLesson.Text = "🔒 Complete Current Lesson";
                            }
                        }
                        else
                        {
                            btnNextLesson.Text = "Last Lesson";
                        }
                    }
                }
            }
            catch
            {
                btnPrevLesson.Enabled = false;
                btnNextLesson.Enabled = false;
            }
        }

        protected void btnPrevLesson_Click(object sender, EventArgs e)
        {
            if (currentViewingLesson > 1)
            {
                Response.Redirect($"Student - LearningCourse.aspx?courseId={courseId}&lesson={currentViewingLesson - 1}");
            }
        }

        protected void btnNextLesson_Click(object sender, EventArgs e)
        {
            int maxUnlocked = GetMaxUnlockedLesson(GetStudentProgress());
            if (currentViewingLesson < maxUnlocked)
            {
                Response.Redirect($"Student - LearningCourse.aspx?courseId={courseId}&lesson={currentViewingLesson + 1}");
            }
        }

        private int GetStudentProgress()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT Progress FROM CourseEnrollment WHERE StudentID = @StudentID AND CourseID = @CourseID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    object result = cmd.ExecuteScalar();
                    return result != null ? Convert.ToInt32(result) : 0;
                }
            }
            catch
            {
                return 0;
            }
        }

        private void LoadCourseInfo()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT Title, Description, InstructorName FROM Courses WHERE CourseID = @CourseID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        lblCourseTitle.Text = reader["Title"].ToString();
                        lblInstructor.Text = reader["InstructorName"].ToString();
                        lblDescription.Text = reader["Description"].ToString();
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading course info: " + ex.Message);
            }
        }

        private void LoadRequestedLesson()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = @"SELECT Title, Content, VideoPath 
                                   FROM CourseMaterial 
                                   WHERE CourseID = @CourseID AND LessonOrder = @LessonOrder";

                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);
                    cmd.Parameters.AddWithValue("@LessonOrder", currentViewingLesson);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        // Load title and content
                        lblMaterialTitle.Text = reader["Title"].ToString();
                        string content = reader["Content"].ToString();

                        // Format content with proper HTML if it's plain text
                        if (!string.IsNullOrEmpty(content))
                        {
                            // If content doesn't contain HTML tags, format it
                            if (!content.Contains("<"))
                            {
                                content = "<p>" + content.Replace("\n", "</p><p>") + "</p>";
                            }
                            lblLearningContent.Text = content;
                        }
                        else
                        {
                            lblLearningContent.Text = "<p>No content available for this lesson.</p>";
                        }

                        // Handle video - UPDATED LOGIC
                        string videoPath = reader["VideoPath"].ToString();
                        if (!string.IsNullOrEmpty(videoPath))
                        {
                            if (IsEmbeddableVideo(videoPath))
                            {
                                // Show embedded video (YouTube, Vimeo, etc.)
                                SetupEmbeddedVideo(videoPath);
                            }
                            else if (IsDirectVideoFile(videoPath))
                            {
                                // Show HTML5 video player for direct video files
                                SetupDirectVideo(videoPath);
                            }
                            else
                            {
                                // Show link to external video
                                SetupVideoLink(videoPath);
                            }
                        }
                        else
                        {
                            // Show placeholder
                            pnlVideoPlayer.Visible = false;
                            pnlVideoPlaceholder.Visible = true;
                        }
                    }
                    else
                    {
                        lblMaterialTitle.Text = "Lesson Not Found";
                        lblLearningContent.Text = "<p>No content available for this lesson. Please contact your instructor.</p>";
                        pnlVideoPlayer.Visible = false;
                        pnlVideoPlaceholder.Visible = true;
                    }

                    reader.Close();
                }

                // Setup quiz link after loading lesson
                SetupQuizLink();
            }
            catch (Exception ex)
            {
                ShowError("Error loading lesson: " + ex.Message);
                lblMaterialTitle.Text = "Error Loading Lesson";
                lblLearningContent.Text = "<p>Unable to load lesson content. Please try again later.</p>";
            }
        }

        private void SetupQuizLink()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Check if there's a quiz for this course
                    string sql = @"SELECT COUNT(*) FROM QuizStudents WHERE CourseID = @CourseID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    int quizCount = Convert.ToInt32(cmd.ExecuteScalar());

                    if (quizCount > 0)
                    {
                        // Check student progress to determine if they can take quiz
                        int studentProgress = GetStudentProgress();
                        int progressNeeded = 50; // Require 50% completion

                        if (studentProgress >= progressNeeded)
                        {
                            // Student has sufficient progress - can take quiz
                            lnkTakeQuiz.NavigateUrl = $"Student - QuizTaking.aspx?courseId={courseId}";
                            lnkTakeQuiz.Visible = true;
                            lnkTakeQuiz.Text = studentProgress >= 100 ? "🏆 Take Final Quiz" : "📝 Take Quiz";
                            lnkTakeQuiz.CssClass = "btn-nav next";
                            lnkTakeQuiz.Attributes.Remove("onclick"); // Remove any click handlers
                        }
                        else
                        {
                            // Student needs more progress - show transparent disabled button
                            lnkTakeQuiz.NavigateUrl = "javascript:void(0);"; // Prevent navigation
                            lnkTakeQuiz.Visible = true;
                            lnkTakeQuiz.Text = $"🔒 Quiz Unlocks at {progressNeeded}%";
                            lnkTakeQuiz.CssClass = "btn-nav disabled";

                            // Add JavaScript for better user feedback
                            string alertMessage = $"Complete at least {progressNeeded}% of the course to unlock the quiz!\\n\\nCurrent Progress: {studentProgress}%\\nNeeded: {progressNeeded}%";
                            lnkTakeQuiz.Attributes.Add("onclick", $"alert('{alertMessage}'); return false;");

                            // Add hover effect for disabled state
                            lnkTakeQuiz.Attributes.Add("title", $"Quiz unlocks when you reach {progressNeeded}% progress");
                        }
                    }
                    else
                    {
                        // No quiz available - show placeholder
                        lnkTakeQuiz.NavigateUrl = "javascript:void(0);";
                        lnkTakeQuiz.Visible = true;
                        lnkTakeQuiz.Text = "📚 Quiz Coming Soon";
                        lnkTakeQuiz.CssClass = "btn-nav disabled";
                        lnkTakeQuiz.Attributes.Add("onclick", "alert('Quiz feature will be available soon!'); return false;");
                        lnkTakeQuiz.Attributes.Add("title", "Quiz feature is under development");
                    }
                }
            }
            catch
            {
                // If any error, show a default quiz button
                lnkTakeQuiz.NavigateUrl = "javascript:void(0);";
                lnkTakeQuiz.Visible = true;
                lnkTakeQuiz.Text = "📚 Quiz Coming Soon";
                lnkTakeQuiz.CssClass = "btn-nav disabled";
                lnkTakeQuiz.Attributes.Add("onclick", "alert('Quiz feature will be available soon!'); return false;");
                lnkTakeQuiz.Attributes.Add("title", "Quiz feature is under development");
            }
        }

        private bool IsEmbeddableVideo(string url)
        {
            return url.Contains("youtube.com") || url.Contains("youtu.be") ||
                   url.Contains("vimeo.com") || url.Contains("embed");
        }

        private bool IsDirectVideoFile(string url)
        {
            string lowerUrl = url.ToLower();
            return lowerUrl.EndsWith(".mp4") || lowerUrl.EndsWith(".webm") ||
                   lowerUrl.EndsWith(".ogg") || lowerUrl.EndsWith(".avi") ||
                   lowerUrl.EndsWith(".mov");
        }

        private void SetupEmbeddedVideo(string videoUrl)
        {
            pnlVideoPlayer.Visible = true;
            pnlVideoPlaceholder.Visible = false;

            // Convert YouTube URL to embed format
            string embedUrl = ConvertToEmbedUrl(videoUrl);

            // Create iframe HTML for embedded video
            string iframeHtml = $@"
                <iframe width='100%' height='450' 
                        src='{embedUrl}' 
                        frameborder='0' 
                        allow='accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture' 
                        allowfullscreen>
                </iframe>";

            // Add the iframe to the video player panel
            pnlVideoPlayer.Controls.Clear();
            pnlVideoPlayer.Controls.Add(new LiteralControl(iframeHtml));
        }

        private void SetupDirectVideo(string videoUrl)
        {
            pnlVideoPlayer.Visible = true;
            pnlVideoPlaceholder.Visible = false;

            // Show the HTML5 video element and set source
            directVideoPlayer.Style["display"] = "block";
            videoSource.Attributes["src"] = videoUrl;

            // Clear any iframe content
            pnlVideoPlayer.Controls.Clear();
            pnlVideoPlayer.Controls.Add(directVideoPlayer);
        }

        private void SetupVideoLink(string videoUrl)
        {
            pnlVideoPlayer.Visible = true;
            pnlVideoPlaceholder.Visible = false;

            // Create a link to the external video
            string linkHtml = $@"
                <div class='external-video-link'>
                    <i class='fas fa-external-link-alt'></i>
                    <h3>External Video Link</h3>
                    <a href='{videoUrl}' target='_blank'>
                        <i class='fas fa-play'></i> Watch Video
                    </a>
                </div>";

            pnlVideoPlayer.Controls.Clear();
            pnlVideoPlayer.Controls.Add(new LiteralControl(linkHtml));
        }

        private string ConvertToEmbedUrl(string videoUrl)
        {
            // Convert YouTube URLs to embed format
            if (videoUrl.Contains("youtube.com/watch?v="))
            {
                string videoId = videoUrl.Split('=')[1].Split('&')[0];
                return $"https://www.youtube.com/embed/{videoId}";
            }
            else if (videoUrl.Contains("youtu.be/"))
            {
                string videoId = videoUrl.Split('/').Last().Split('?')[0];
                return $"https://www.youtube.com/embed/{videoId}";
            }
            else if (videoUrl.Contains("vimeo.com/"))
            {
                string videoId = videoUrl.Split('/').Last().Split('?')[0];
                return $"https://player.vimeo.com/video/{videoId}";
            }

            // If already an embed URL or unknown format, return as is
            return videoUrl;
        }

        private void LoadStudentProgress()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string sql = "SELECT Progress FROM CourseEnrollment WHERE StudentID = @StudentID AND CourseID = @CourseID";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    cmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    object result = cmd.ExecuteScalar();

                    if (result != null)
                    {
                        int progress = result != DBNull.Value ? Convert.ToInt32(result) : 0;
                        lblProgressPercentage.Text = progress.ToString();
                        progressBar.Style["width"] = progress + "%";

                        // Update completion button based on progress and current lesson
                        UpdateCompletionButton(progress);
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading progress: " + ex.Message);
            }
        }

        private void UpdateCompletionButton(int currentProgress)
        {
            if (totalLessons == 0)
            {
                btnMarkComplete.Enabled = false;
                btnMarkComplete.Text = "No Lessons Available";
                return;
            }

            int progressPerLesson = 100 / totalLessons;
            int currentLessonFromProgress = GetLessonOrderFromProgress(currentProgress);

            if (currentProgress >= 100)
            {
                btnMarkComplete.Enabled = false;
                btnMarkComplete.Text = "🏆 Course Completed";
                btnMarkComplete.CssClass = "btn-complete btn-secondary";
            }
            else if (currentViewingLesson == currentLessonFromProgress)
            {
                btnMarkComplete.Enabled = true;
                btnMarkComplete.Text = $"Mark as Complete (+{progressPerLesson}%)";
                btnMarkComplete.CssClass = "btn-complete";
            }
            else if (currentViewingLesson < currentLessonFromProgress)
            {
                btnMarkComplete.Enabled = false;
                btnMarkComplete.Text = "✅ Already Completed";
                btnMarkComplete.CssClass = "btn-complete btn-secondary";
            }
            else
            {
                btnMarkComplete.Enabled = false;
                btnMarkComplete.Text = "🔒 Complete Previous Lessons First";
                btnMarkComplete.CssClass = "btn-complete btn-secondary";
            }
        }

        protected void btnMarkComplete_Click(object sender, EventArgs e)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string getProgressSql = @"SELECT Progress FROM CourseEnrollment 
                                     WHERE StudentID = @StudentID AND CourseID = @CourseID";

                    SqlCommand getCmd = new SqlCommand(getProgressSql, conn);
                    getCmd.Parameters.AddWithValue("@StudentID", studentId);
                    getCmd.Parameters.AddWithValue("@CourseID", courseId);

                    conn.Open();
                    object currentProgressObj = getCmd.ExecuteScalar();

                    if (currentProgressObj != null)
                    {
                        int currentProgress = Convert.ToInt32(currentProgressObj);
                        int currentLessonOrder = GetLessonOrderFromProgress(currentProgress);

                        if (currentViewingLesson != currentLessonOrder)
                        {
                            ShowError("You can only complete your current lesson!");
                            return;
                        }

                        if (currentProgress >= 100)
                        {
                            ShowError("You have already completed this course!");
                            return;
                        }

                        // Calculate progress increase based on total lessons
                        int progressPerLesson = totalLessons > 0 ? 100 / totalLessons : 25;
                        int newProgress = Math.Min(currentProgress + progressPerLesson, 100);

                        string updateSql = @"UPDATE CourseEnrollment 
                                     SET Progress = @NewProgress 
                                     WHERE StudentID = @StudentID AND CourseID = @CourseID";

                        SqlCommand updateCmd = new SqlCommand(updateSql, conn);
                        updateCmd.Parameters.AddWithValue("@NewProgress", newProgress);
                        updateCmd.Parameters.AddWithValue("@StudentID", studentId);
                        updateCmd.Parameters.AddWithValue("@CourseID", courseId);

                        int rowsAffected = updateCmd.ExecuteNonQuery();

                        if (rowsAffected > 0)
                        {
                            if (newProgress >= 100)
                            {
                                ShowSuccess($"🏆 Lesson {currentViewingLesson} completed! Course finished!");
                            }
                            else
                            {
                                ShowSuccess($"✅ Lesson {currentViewingLesson} completed! Progress: {currentProgress}% → {newProgress}%");
                                // Auto-navigate to next lesson if available
                                int nextLesson = currentViewingLesson + 1;
                                if (nextLesson <= totalLessons)
                                {
                                    Response.Redirect($"Student - LearningCourse.aspx?courseId={courseId}&lesson={nextLesson}");
                                }
                            }

                            // Refresh the page to update progress display
                            Response.Redirect($"Student - LearningCourse.aspx?courseId={courseId}&lesson={currentViewingLesson}");
                        }
                        else
                        {
                            ShowError("Failed to update progress. Please try again.");
                        }
                    }
                    else
                    {
                        ShowError("Enrollment not found. Please contact support.");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error completing lesson: " + ex.Message);
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("LandingPage.aspx");
        }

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
    }
}