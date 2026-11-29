<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="HomePage.aspx.cs" Inherits="SeniorProject.HomePage" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Home </title>

    
    <script runat="server">
        protected void HomeLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            System.Web.Security.FormsAuthentication.SignOut();
            Response.Redirect("LogInPage.aspx");
        }
    </script>
    <link rel="stylesheet" href="StyleSheet.css?v=9" />
</head>

<body class="home-page">
    <form id="form1" runat="server">

        <header class="top-menu">
            <a href="HomePage.aspx" class="home-logo">
            </a>

            <nav class="nav-links">
                <a href="HomePage.aspx" class="nav-link active">Home</a>
                <a href="Channels.aspx" class="nav-link">Channels</a>
                <a href="AccountSettings.aspx" class="nav-link">Settings</a>

                <div class="home-account-dropdown" id="homeAccountDropdown">
                    <asp:HyperLink ID="UserGreeting" runat="server"
                    NavigateUrl="AccountSettings.aspx"
                    CssClass="nav-link account-link">My Account</asp:HyperLink>
                    <div id="homeAccountMenu" class="home-account-menu" hidden>
                        <asp:Button ID="HomeLogout" runat="server" Text="Logout"
                            CssClass="home-logout" CausesValidation="false"
                            OnClick="HomeLogout_Click" />
                    </div>
                </div>
            </nav>
        </header>

        <main class="home-container">

            <section class="welcome-section">
                <div class="welcome-text">
                    <span class="welcome-label">
                        YOUR SPACE. YOUR PEOPLE. YOUR FUTURE.
                    </span>

                    <h1>
                        Hey, <asp:Label ID="lblWelcomeName" runat="server"
                            Text="girl" />!
                        <br />
                        <span>Welcome to your space.</span>
                    </h1>

                    <p class="welcome-description">
                        A place to connect, share ideas, talk about what
                        matters, and grow together. There's a seat for you here.
                    </p>
                </div>

                <div class="welcome-art">
                    <div class="art-circle circle-one"></div>
                    <div class="art-circle circle-two"></div>

                    <div class="art-card">
                        <span class="art-sparkle">✳</span>
                        <div class="art-heart">♡</div>
                        <h2>Big ideas.</h2>
                        <h2>Real connections.</h2>
                        <p>There's room for you to grow here.</p>

                    </div>

                    <span class="floating-decoration decoration-one">♡</span>
                    <span class="floating-decoration decoration-two">✳</span>
                    <span class="floating-decoration decoration-three">✦</span>
                </div>
            </section>

            <section class="home-section">
                <div class="section-heading">
                    <div>
                        <span class="section-label">YOUR COMMUNITY</span>
                        <h2>Where do you want to go?</h2>
                        <p>Pick up where you left off or explore something new.</p>
                    </div>

                    <span class="heading-heart">♡</span>
                </div>

                <div class="feature-grid">

                    <a href="Channels.aspx" class="feature-card">
                        <div class="feature-icon pink-icon">✳</div>
                        <span class="feature-tag">CONNECT &amp; SHARE</span>
                        <h3>Explore Channels</h3>
                        <p>
                            Find conversations, share your thoughts, and
                            connect with your community.
                        </p>
                        <span class="feature-link">
                            Find your people <span>→</span>
                        </span>
                    </a>

                    <a href="AccountSettings.aspx" class="feature-card">
                        <div class="feature-icon lavender-icon">♡</div>
                        <span class="feature-tag">MAKE IT YOURS</span>
                        <h3>Your Account</h3>
                        <p>
                            Update your profile and keep your account
                            details the way you like them.
                        </p>
                        <span class="feature-link">
                            View your settings <span>→</span>
                        </span>
                    </a>

                    <div class="quote-card">
                        <span class="quote-mark">“</span>
                        <p>
                            Your ideas matter. Your voice matters.
                            You belong in every room you walk into.
                        </p>
                        <span class="quote-footer">
                            A LITTLE REMINDER FOR YOU ♡
                        </span>
                        <div class="quote-decoration">✿</div>
                    </div>

                </div>
            </section>

            <footer class="home-footer">
                <a href="HomePage.aspx" class="footer-logo">
                </a>
                <span>Made for connection, creativity &amp; community ♡</span>
            </footer>

        </main>
    </form>
    <script>
        (function () {
            var dropdown = document.getElementById('homeAccountDropdown');
    var greeting = document.getElementById('<%= UserGreeting.ClientID %>');
    var menu = document.getElementById('homeAccountMenu');
    greeting.setAttribute('aria-expanded', 'false');
    greeting.setAttribute('aria-controls', menu.id);
    function setOpen(open) {
        menu.hidden = !open;
        greeting.setAttribute('aria-expanded', String(open));
    }
    greeting.addEventListener('click', function (event) {
        event.preventDefault();
        setOpen(menu.hidden);
    });
    document.addEventListener('click', function (event) {
        if (!dropdown.contains(event.target)) setOpen(false);
    });
    document.addEventListener('keydown', function (event) {
        if (event.key === 'Escape' && !menu.hidden) {
            setOpen(false);
            greeting.focus();
        }
    });
})();
</script>
</body>
</html>
