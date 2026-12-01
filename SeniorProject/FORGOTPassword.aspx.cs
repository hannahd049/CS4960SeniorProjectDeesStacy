using System;
using System.Threading.Tasks;
using System.Web.UI;
using MailKit.Net.Smtp;
using MailKit.Security;
using MimeKit;

namespace SeniorProject
{
    public partial class ForgotPassword : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected async void btnSendEmail_Click(object sender, EventArgs e)
        {
            string recipientEmail = txtEmail.Text.Trim();

            if (string.IsNullOrEmpty(recipientEmail))
            {
                lblMessage.Text = "Please enter your email address.";
                return;
            }

            try
            {
                // YOUR GMAIL ADDRESS
                string senderEmail = "alexisstacy311@gmail.com";

                // YOUR GOOGLE APP PASSWORD
                string appPassword = "evbl sutj ibdo yygh";

                // Temporary reset link for testing
                string resetLink =
                Request.Url.GetLeftPart(UriPartial.Authority)
                + "/ForgotResetPassword.aspx?email="
                + Server.UrlEncode(recipientEmail);

                // Create the email
                var message = new MimeMessage();

                message.From.Add(
                    new MailboxAddress(
                        "Reset your password",
                        senderEmail
                    )
                );

                message.To.Add(
                    new MailboxAddress(
                        "",
                        recipientEmail
                    )
                );

                message.Subject =
                    "Reset Your Password";

                var builder = new BodyBuilder();

                builder.HtmlBody = $@"
<!DOCTYPE html>
<html>
<body style='
    margin:0;
    padding:40px;
    background-color:#fff5f8;
    font-family:Arial,sans-serif;
'>

<div style='
    max-width:500px;
    margin:auto;
    background:white;
    padding:35px;
    border-radius:18px;
    box-shadow:0 4px 15px rgba(0,0,0,0.10);
    border:2px solid #f3c6d3;
'>

    <h1 style='
        text-align:center;
        color: #b565a7;
    '>
        Reset Your Password
    </h1>

    <p style='
        color:#555555;
        font-size:16px;
        text-align:center;
    '>
        We received a request to reset your Senior Project password.
    </p>

    <p style='
        color:#555555;
        font-size:16px;
        text-align:center;
    '>
        Click the button below to reset your password.
    </p>

    <div style='
        text-align:center;
        margin:30px 0;
    '>

        <a href='{resetLink}'
           style='
                background-color:#d46a92;
                color:white;
                padding:14px 28px;
                text-decoration:none;
                border-radius:8px;
                font-size:16px;
                font-weight:bold;
                display:inline-block;
           '>
            Reset My Password
        </a>

    </div>

    <p style='
        color:#777777;
        text-align:center;
        font-size:13px;
    '>
        If you did not request a password reset, you can safely ignore this email.
    </p>

    <hr style='
        border:none;
        border-top:1px solid #eeeeee;
        margin:25px 0;
    '>

    <p style='
        text-align:center;
        color:#999999;
        font-size:12px;
    '>
        Senior Project
    </p>

</div>

</body>
</html>";


                message.Body = builder.ToMessageBody();

                // Connect to Gmail
                using (var smtp = new SmtpClient())
                {
                    await smtp.ConnectAsync(
                        "smtp.gmail.com",
                        587,
                        SecureSocketOptions.StartTls
                    );

                    // Login using Gmail + App Password
                    await smtp.AuthenticateAsync(
                        senderEmail,
                        appPassword
                    );

                    // Send the email
                    await smtp.SendAsync(message);

                    await smtp.DisconnectAsync(true);
                }

                lblMessage.Text =
                    "Password reset email sent successfully!";
            }
            catch (Exception ex)
            {
                lblMessage.Text =
                    "Email Error: " + ex.Message;
            }
        }
    }
}