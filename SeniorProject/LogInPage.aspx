<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="LogInPage.aspx.cs" Inherits="SeniorProject.LogInPage" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" href="StyleSheet.css?v=9" />
    <title>Login to Your Account</title>

    <script>
        function clearUserError() {
            document.getElementById('<%= lblUserError.ClientID %>').innerText = "";
        }

        function clearPassError() {
            document.getElementById('<%= lblPassError.ClientID %>').innerText = "";
        }
    </script>
</head>

<body class="auth-page login-page">
    <form id="form1" runat="server">

        <div class="login-card">

            <h2>Welcome Back</h2>

            <asp:Label runat="server"
                AssociatedControlID="txtEmail"
                CssClass="login-email-label"
                Text="Email:" />

            <asp:TextBox ID="txtEmail"
                runat="server"
                onkeyup="clearUserError()"
                CssClass="tb login-input" />

            <asp:Label ID="lblUserError"
                runat="server"
                CssClass="login-error email-error" />

            <asp:Label runat="server"
                AssociatedControlID="txtPassword"
                CssClass="login-password-label"
                Text="Password:" />

            <asp:TextBox ID="txtPassword"
                runat="server"
                TextMode="Password"
                onkeyup="clearPassError()"
                CssClass="login-input password-input" />

            <asp:Label ID="lblPassError"
                runat="server"
                CssClass="login-error" />

            <div class="forgot-link-wrap">

                <asp:HyperLink ID="lnkForgotPassword"
                    runat="server"
                    NavigateUrl="~/FORGOTPassword.aspx"
                    Text="Forgot your password?"
                    CssClass="forgot-link" />

            </div>

            <asp:Button ID="btnLogin"
                runat="server"
                Text="Log In"
                OnClick="btnLogin_Click"
                CssClass="login-submit" />

            <p class="register-prompt">
                Not registered?

                <asp:HyperLink ID="lnkCreateAccount"
                    runat="server"
                    NavigateUrl="~/EmailVeri2.aspx"
                    Text="Create an account"
                    CssClass="register-link" />

            </p>

            <asp:Label ID="lblMessage"
                runat="server"
                CssClass="login-message" />

        </div>

    </form>
</body>
</html>