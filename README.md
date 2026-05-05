# StudyBro Learning Platform

StudyBro is an ASP.NET Web Forms learning management prototype for students, lecturers, and administrators. It was built as a university coursework project and demonstrates role-based learning workflows: account registration, course management, course learning pages, quizzes, badges, personal notes, profile management, and a simple discussion forum.

The application targets the .NET Framework 4.7.2 and uses SQL Server LocalDB through an attached `.mdf` database.

## Features

### Student

- Register and log in as a student.
- Browse available courses and view course learning content.
- Track course progress through course enrollment records.
- Take course quizzes and view pass/fail results.
- Earn quiz badges after successful quiz attempts.
- Create, edit, and delete personal study notes.
- Create and interact with forum posts.
- Manage profile details, password, and profile picture.

### Lecturer

- Register and log in as a lecturer.
- View lecturer dashboard data.
- View assigned courses and course details.
- Upload and manage course notes or materials.
- Create, edit, and manage quizzes for courses.
- Participate in the forum.
- Manage lecturer profile and account settings.

### Administrator

- Log in through the admin portal.
- View platform-level user statistics.
- Manage users across Student, Lecturer, and Admin roles.
- Create and assign courses to lecturers.
- Upload course thumbnails.
- Manage forum content.
- Update profile details and profile images.

## Tech Stack

- **Framework:** ASP.NET Web Forms
- **Language:** C#
- **Runtime:** .NET Framework 4.7.2
- **Database:** SQL Server LocalDB / SQL Server Express
- **Data access:** ADO.NET (`System.Data.SqlClient`)
- **Frontend:** Web Forms server controls, HTML, CSS, JavaScript
- **UI libraries:** Bootstrap 5.2.3, jQuery 3.7.0, Modernizr 2.8.3
- **ASP.NET packages:** FriendlyUrls, Web Optimization, ScriptManager WebForms
- **IDE:** Visual Studio 2022

## Project Structure

```text
.
+-- Lecture Student (Update).sln
+-- Lecture Student (Update)/
|   +-- App_Start/
|   |   +-- BundleConfig.cs
|   |   +-- RouteConfig.cs
|   +-- Content/
|   |   +-- Bootstrap and site CSS files
|   +-- Scripts/
|   |   +-- Bootstrap, jQuery, Modernizr, and WebForms scripts
|   +-- uploads/
|   |   +-- thumbnails/
|   +-- Admin - *.aspx
|   +-- Lecture - *.aspx
|   +-- Student - *.aspx
|   +-- ForumPostDetails.aspx
|   +-- LandingPage.aspx
|   +-- Login.aspx
|   +-- Site.Master
|   +-- Web.config
|   +-- packages.config
+-- packages/
    +-- NuGet package cache from the original Visual Studio project
```

## Main Pages

| Area | Pages |
| --- | --- |
| Public | `LandingPage.aspx`, `Login.aspx`, `Default.aspx`, `About.aspx`, `Contact.aspx` |
| Student | `Student - Registration.aspx`, `Student - Login.aspx`, `Student - Dashboard.aspx`, `Student - Courses.aspx`, `Student - LearningCourse.aspx`, `Student - QuizTaking.aspx`, `Student - QuizBadge.aspx`, `Student - PersonalNotes.aspx`, `Student - Forum.aspx`, `Student - Profile.aspx`, `Student - Settings.aspx` |
| Lecturer | `Lecture - Registration.aspx`, `Lecture - Login.aspx`, `Lecture - Dashboard.aspx`, `Lecture - Courses.aspx`, `Lecture - CourseDetails.aspx`, `Lecture - Notes.aspx`, `Lecture - CreateQuiz.aspx`, `Lecture - EditQuiz.aspx`, `Lecture - ManageQuizzes.aspx`, `Lecture - Forum.aspx`, `Lecture - Profile.aspx`, `Lecture - Settings.aspx` |
| Admin | `Admin - Login.aspx`, `Admin - Dashboard.aspx`, `Admin - AccountManagement.aspx`, `Admin - CourseManagement.aspx`, `Admin - CustomizeProfile.aspx`, `Admin - Forum.aspx` |
| Shared | `ForumPostDetails.aspx`, `Site.Master`, `Site.Mobile.Master`, `ViewSwitcher.ascx` |

## Database

The application reads its connection string from `Web.config`:

```xml
<add name="StudyBro - DB"
     connectionString="Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=&quot;|DataDirectory|\StudyBro - DB.mdf&quot;;Integrated Security=True"
     providerName="System.Data.SqlClient" />
```

The original local setup expected these database files:

```text
Lecture Student (Update)/App_Data/StudyBro - DB.mdf
Lecture Student (Update)/App_Data/StudyBro - DB_log.ldf
```

In the current checkout, the `App_Data` folder is not present and database files are intentionally not included for public release. To run the full application, restore the original LocalDB database files or create a compatible SQL Server database and update `Web.config`.

Tables inferred from the code include:

- `UserTable`
- `Courses`
- `CourseMaterial`
- `CourseEnrollment` / `CourseEnrollments`
- `Quiz`
- `QuizStudents`
- `QuizAttempt` / `QuizAttempts`
- `QuizAnswer`
- `QuizBadge`
- `PersonalNotes`
- `ForumPosts`
- `ForumComments`
- `ForumPostImages`
- `AssignmentSubmissions`
- `Grades`
- `StudyGroups`
- `StudyGroupMembers`
- `Announcements`

## Getting Started

### Prerequisites

- Windows
- Visual Studio 2022 with ASP.NET and web development workload
- .NET Framework 4.7.2 developer pack
- SQL Server LocalDB or SQL Server Express
- NuGet package restore enabled in Visual Studio

### Run Locally

1. Open `Lecture Student (Update).sln` in Visual Studio.
2. Restore NuGet packages when prompted.
3. Restore or create the `App_Data/StudyBro - DB.mdf` database.
4. Confirm the `StudyBro - DB` connection string in `Lecture Student (Update)/Web.config`.
5. Set `LandingPage.aspx` or `Login.aspx` as the start page.
6. Run the project with IIS Express.

The project is configured to use IIS Express with this local URL:

```text
https://localhost:44314/
```

### Build Notes

This is a classic .NET Framework Web Forms project. The plain .NET SDK CLI is not enough to build it because the project imports Visual Studio web application targets:

```text
Microsoft.WebApplication.targets
```

Use Visual Studio 2022 or Visual Studio Build Tools with the ASP.NET web workload installed.

## Authentication Notes

The project has separate login pages for students, lecturers, and administrators, plus a shared `Login.aspx` flow. Session variables are used to track the current user and role.

Some registration and login paths store or compare passwords differently:

- Student registration encodes passwords with Base64 before saving.
- Some login paths verify Base64-encoded passwords.
- Some older lecturer/shared login paths compare the submitted password directly.

Base64 is not password hashing. Before using this project beyond a coursework/demo setting, replace the password handling with a proper password hashing mechanism such as ASP.NET Identity password hashing, PBKDF2, bcrypt, or Argon2.

## Public Repository Notes

This repository is safe to document as an old coursework prototype, but do a final cleanup before pushing:

- Do not commit `.vs/`, `bin/`, `obj/`, or generated package output.
- Do not commit real user profile photos, forum uploads, or private database files.
- If you include a demo database, make sure it contains only synthetic users and synthetic course/forum content.
- Replace any real names, emails, or profile images with mock data.
- Keep the LocalDB setup documented so reviewers understand why the app needs a database restore.

## Known Limitations

- The database schema and seed data are not included in the current checkout.
- Several pages depend directly on SQL table names and columns, so schema drift can break runtime flows.
- Password handling is suitable only for a prototype.
- Role/session keys are not fully consistent across all pages (`UserID`, `UserId`, `userId`, `studentId`, `lecturerId` are all used in different places).
- The repository currently contains generated build artifacts from Visual Studio in the source folder; these are ignored by `.gitignore`.
- There is no automated test suite in the current project.

## Suggested Roadmap

- Add a database schema script and synthetic seed data.
- Normalize authentication into one login flow with consistent session keys.
- Replace Base64/plain-password logic with secure password hashing.
- Move repeated sidebar/profile loading logic into shared helper classes or user controls.
- Add validation around uploaded files and store uploads outside source-controlled folders.
- Add a short screenshot section once the database is restored and the app can be run locally.

## License

No license file is currently included. Add a license before publishing publicly if you want others to reuse or modify the code.
