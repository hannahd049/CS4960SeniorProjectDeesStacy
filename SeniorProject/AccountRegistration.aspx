<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="AccountRegistration.aspx.cs" Inherits="SeniorProject.AccountRegistration" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" href="StyleSheet.css?v=9" />
    <title>Create Your Account</title>
</head>
<body class="auth-page registration-page">
    <form id="form1" runat="server">
        <div>
            <asp:Label ID="createtitle" runat="server" Text="Create Your Account" CssClass="title-container" />
            <div class="bubble-section">
                <asp:Label runat="server" AssociatedControlID="FnameTB" Text="First Name:" />
                <asp:TextBox ID="FnameTB" runat="server" />
                <asp:RequiredFieldValidator ID="RequiredFieldValidator1" runat="server" ControlToValidate="FnameTB" ErrorMessage="First name is required!" CssClass="registration-error" Display="Dynamic" />
                <br /><br />

                <asp:Label runat="server" AssociatedControlID="LnameTB" Text="Last Name:" />
                <asp:TextBox ID="LnameTB" runat="server" />
                <asp:RequiredFieldValidator ID="RequiredFieldValidator4" runat="server" ControlToValidate="LnameTB" ErrorMessage="Last name is required!" CssClass="registration-error" Display="Dynamic" />
                <br /><br />

                <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email:" />
                <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" />
                <asp:RequiredFieldValidator ID="RequiredFieldValidator5" runat="server" ControlToValidate="txtEmail" ErrorMessage="Email is required!" CssClass="registration-error" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="EmailValidator" runat="server" ControlToValidate="txtEmail" ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Enter a valid email address!" CssClass="registration-error" Display="Dynamic" />
                <br /><br />

                <asp:Label runat="server" AssociatedControlID="txtUsername" Text="Create a Username:" />
                <asp:TextBox ID="txtUsername" runat="server" />
                <asp:RequiredFieldValidator ID="RequiredFieldValidator2" runat="server" ControlToValidate="txtUsername" ErrorMessage="Username is required!" CssClass="registration-error" Display="Dynamic" />
                <br /><br />

                <asp:Label runat="server" AssociatedControlID="txtPassword" Text="Set Your Password:" />
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" />
                <asp:RequiredFieldValidator ID="RequiredFieldValidator3" runat="server" ControlToValidate="txtPassword" ErrorMessage="Password is required!" CssClass="registration-error" Display="Dynamic" />
                <br /><br />

                <asp:Button ID="registerbutton" runat="server" Text="Register" OnClick="registerbutton_Click" CssClass="btn" />
            </div>
        </div>
    </form>
</body>
</html>
