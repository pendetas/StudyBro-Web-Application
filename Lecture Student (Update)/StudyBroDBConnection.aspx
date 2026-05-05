<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="StudyBroDBConnection.aspx.cs" Inherits="Lecture_Student__Update_.StudyBroDBConnection" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <asp:SqlDataSource ID="SqlDataSource1" runat="server" ConnectionString="<%$ ConnectionStrings:StudyBro - DB %>" SelectCommand="SELECT * FROM [Courses]"></asp:SqlDataSource>
        </div>
    </form>
</body>
</html>
