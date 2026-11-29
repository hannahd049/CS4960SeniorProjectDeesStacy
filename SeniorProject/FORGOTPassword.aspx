<%@ Page Language="C#" AutoEventWireup="true" Async="true" CodeBehind="ForgotPassword.aspx.cs" Inherits="SeniorProject.ForgotPassword" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" href="StyleSheet.css?v=9" />
    <title>Forgot Password</title>
    <script>
        function clearError() {
            document.getElementById('<%= lblMessage.ClientID %>').innerText = "";
        }
    </script>
</head>
<body class="forgot-page">
    <form id="form1" runat="server">
        <div class="bubble-section">
            <h2 class="h2">Forgot Password?</h2>
            <p class="p">Enter your email address and we'll send you a link to reset your password.</p>
            <label for="txtEmail" class="forgot-label">Email Address:</label>
            <asp:TextBox ID="txtEmail" runat="server" onkeyup="clearError()" CssClass="tb" />
            <asp:Label ID="lblMessage" runat="server" CssClass="password-message" />
            <asp:Button ID="btnSendEmail" runat="server" Text="Resend Link?" OnClick="btnSendEmail_Click" CssClass="btn" />
            <div class="forgot-back">
                <asp:HyperLink ID="lnkBackToLogin" runat="server" NavigateUrl="~/LogInPage.aspx" Text="Back to Login" CssClass="forgot-link" />
            </div>
        </div>
    </form>
</body>
</html>
