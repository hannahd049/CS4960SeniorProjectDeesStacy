<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ForgotResetPassword.aspx.cs" Inherits="SeniorProject.ForgotResetPassword" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" href="StyleSheet.css?v=9" />
    <title>Reset Password</title>
    <script>
        function clearError() {
            document.getElementById('<%= lblMessage.ClientID %>').innerText = "";
        }
    </script>
</head>
<body class="reset-page">
    <form id="form1" runat="server">
        <div class="reset-card">
            <h2>Reset Your Password</h2>
            <label for="txtEmail">Email:</label>
            <asp:TextBox ID="txtEmail" runat="server" onkeyup="clearError()" CssClass="reset-input" />
            <label for="txtNewPassword">New Password:</label>
            <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" onkeyup="clearError()" CssClass="reset-input" />
            <label for="txtConfirmPassword">Confirm Password:</label>
            <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" onkeyup="clearError()" CssClass="reset-input" />
            <asp:Label ID="lblMessage" runat="server" CssClass="password-message" />
            <asp:Button ID="btnReset" runat="server" Text="Reset Password" OnClick="btnReset_Click" CssClass="reset-button" />
        </div>
    </form>
</body>
</html>
