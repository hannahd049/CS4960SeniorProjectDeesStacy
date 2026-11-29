<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="AccountSettings.aspx.cs"
    Inherits="SeniorProject.AccountSettings" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" href="StyleSheet.css?v=9" />
    <title>Account Settings</title>

    <script>
        function toggleSection(id) {
            var section = document.getElementById(id);

            section.style.display =
                getComputedStyle(section).display === "none"
                    ? "block"
                    : "none";
        }

        function showPasswordSection() {
            toggleSection("passwordSection");
        }

        function showPictureSection() {
            toggleSection("pictureSection");
        }

        function showTab(tabId, button) {
            document.getElementById("accountTab").style.display =
                tabId === "accountTab" ? "block" : "none";

            document.getElementById("profileTab").style.display =
                tabId === "profileTab" ? "block" : "none";

            var buttons =
                document.querySelectorAll(".sidebar-link");

            buttons.forEach(function (item) {
                item.classList.remove("active");
            });

            button.classList.add("active");

            document.getElementById("activeTab").value = tabId;
        }

        function restoreTab() {
            var tab = document.getElementById("activeTab").value;

            if (tab === "profileTab") {
                showTab(
                    "profileTab",
                    document.getElementById("profileNav")
                );
            }
        }

        function updateBadges() {
            var major =
                document.getElementById(
                    '<%= ddlMajor.ClientID %>'
                ).value;

            var year =
                document.getElementById(
                    '<%= ddlYear.ClientID %>'
                ).value;

            document.getElementById("majorPreview").textContent =
                major || "Major not selected";

            document.getElementById("yearPreview").textContent =
                year || "Year not selected";
        }

        function clearNameError() {
            var label =
                document.getElementById(
                    '<%= lblNameError.ClientID %>'
                );

            if (label) {
                label.innerText = "";
            }
        }

        function clearPasswordErrors() {
            var label =
                document.getElementById(
                    '<%= lblPassError.ClientID %>'
                );

            if (label) {
                label.innerText = "";
            }
        }

        function showDeletePopup() {
            document.getElementById("deletePopup").style.display =
                "flex";
        }

        function closeDeletePopup() {
            document.getElementById("deletePopup").style.display =
                "none";
        }

        window.addEventListener("DOMContentLoaded", function () {
            restoreTab();
            updateBadges();
        });
    </script>
</head>

<body class="settings-page">
<form id="form1" runat="server">

    <input type="hidden"
        id="activeTab"
        name="activeTab"
        value="<%= Request.Form["activeTab"] == "profileTab" ? "profileTab" : "accountTab" %>" />

    <div class="settings-layout">

        <!-- SIDEBAR -->

        <aside class="settings-sidebar">

            <h2 class="settings-title">Settings</h2>

            <p class="sidebar-subtitle">
                Manage your account and profile.
            </p>

            <nav>
                <button type="button"
                    id="accountNav"
                    class="sidebar-link active"
                    onclick="showTab('accountTab', this)">
                       Account
                </button>

                <button type="button"
                    id="profileNav"
                    class="sidebar-link"
                    onclick="showTab('profileTab', this)">
                      Profile
                </button>
            </nav>

            <a href="HomePage.aspx" class="sidebar-link settings-back-link">
                Back
            </a>

        </aside>

        <main class="settings-content">

            <!-- ACCOUNT TAB -->

            <div id="accountTab">

                <div class="page-heading">
                    <h1>Account Settings</h1>
                    <p>
                        Update your personal information
                        and keep your account secure.
                    </p>
                </div>

                <!-- PERSONAL INFORMATION -->

                <section class="settings-card">

                    <div class="card-heading">
                        <span class="card-icon">✎</span>

                        <div>
                            <h2>Personal Information</h2>
                            <p>Edit your account details.</p>
                        </div>
                    </div>

                    <div class="field-grid">

                        <div class="field">
                            <label>First Name</label>

                            <asp:TextBox
                                ID="txtFirstName"
                                runat="server" />
                        </div>

                        <div class="field">
                            <label>Last Name</label>

                            <asp:TextBox
                                ID="txtLastName"
                                runat="server" />
                        </div>

                    </div>

                    <div class="field">
                        <label>Username</label>

                        <asp:TextBox
                            ID="txtUsername"
                            runat="server"
                            onkeyup="clearNameError()" />

                        <asp:Label
                            ID="lblNameError"
                            runat="server"
                            CssClass="error-message" />
                    </div>

                    <div class="field">
                        <label>Email Address</label>

                        <asp:Label
                            ID="lblEmail"
                            runat="server"
                            CssClass="read-only" />

                        <p class="helper">
                            Your email address cannot be
                            changed here.
                        </p>
                    </div>

                </section>

                <!-- PASSWORD -->

                <section class="settings-card">

                    <div class="card-heading">
                        <span class="card-icon">♢</span>

                        <div>
                            <h2>Password &amp; Security</h2>
                            <p>Keep your account protected.</p>
                        </div>
                    </div>

                    <div class="field">
                        <label>Password</label>

                        <div class="password-display">

                            <span class="password-dots">
                                ••••••••••
                            </span>

                            <asp:Button
                                ID="btnShowPassword"
                                runat="server"
                                Text="Change Password"
                                CssClass="soft-button"
                                UseSubmitBehavior="false"
                                OnClientClick="showPasswordSection(); return false;" />

                        </div>
                    </div>

                    <div id="passwordSection"
                        class="expand-panel"
                        style='display:<%= ShowPasswordSection ? "block" : "none" %>'>

                        <div class="field">
                            <label>Current Password</label>

                            <asp:TextBox
                                ID="txtCurrentPassword"
                                runat="server"
                                TextMode="Password"
                                onkeyup="clearPasswordErrors()" />
                        </div>

                        <div class="field">
                            <label>New Password</label>

                            <asp:TextBox
                                ID="txtNewPassword"
                                runat="server"
                                TextMode="Password"
                                onkeyup="clearPasswordErrors()" />
                        </div>

                        <div class="field">
                            <label>Confirm New Password</label>

                            <asp:TextBox
                                ID="txtConfirmPassword"
                                runat="server"
                                TextMode="Password"
                                onkeyup="clearPasswordErrors()" />

                            <asp:Label
                                ID="lblPassError"
                                runat="server"
                                CssClass="error-message" />
                        </div>

                        <p class="helper">
                            Click Save Account to update your password.
                        </p>

                    </div>

                </section>

                <!-- ACCOUNT BUTTONS -->

                <div class="actions">

                    <asp:Button
                        ID="btnSave"
                        runat="server"
                        Text="Save Account"
                        CssClass="primary-button"
                        OnClick="btnSave_Click" />

                </div>

                <asp:Label
                    ID="lblMessage"
                    runat="server"
                    CssClass="status-message" />

                <!-- DELETE ACCOUNT -->

                <section class="settings-card">

                    <div class="danger-row">

                        <div>
                            <h3>Delete Account</h3>

                            <p>
                                Permanently remove your account
                                and its data.
                            </p>
                        </div>

                        <asp:LinkButton
                            ID="btnDeleteAccount"
                            runat="server"
                            Text="Delete Account"
                            CssClass="danger-button"
                            OnClientClick="showDeletePopup(); return false;" />

                    </div>

                </section>

            </div>

            <!-- PROFILE TAB -->

            <div id="profileTab" style="display:none;">

                <div class="page-heading">
                    <h1>Profile Settings</h1>

                    <p>
                        Customize the information on your
                        student social profile.
                    </p>
                </div>


                <asp:Label ID="lblProfileMessage" runat="server" CssClass="status-message" />
                <!-- PROFILE PICTURE -->

                <section class="settings-card">

                    <div class="card-heading">
                        <span class="card-icon">♡</span>
                        <div>
                            <h2>Profile Picture</h2>
                            <p>Choose how your profile appears.</p>
                        </div>
                    </div>

                    <div class="avatar-row">

                        <asp:Image
                            ID="imgProfile"
                            runat="server"
                            CssClass="profile-avatar"
                            ImageUrl="~/Images/default_profile_image.jpg" />

                        <div class="avatar-copy">
                            <h3>Your photo</h3>

                            <p>
                                Upload a picture to personalize
                                your account.
                            </p>

                            <asp:Button
                                ID="btnShowPicture"
                                runat="server"
                                Text="Change Picture"
                                CssClass="soft-button"
                                UseSubmitBehavior="false"
                                OnClientClick="showPictureSection(); return false;" />
                        </div>

                    </div>

                    <div id="pictureSection"
                        class="expand-panel"
                        style="display:none;">

                        <div class="field">
                            <label>Choose a new picture</label>

                            <asp:FileUpload
                                ID="fileProfilePic"
                                runat="server" />
                        </div>

                        <asp:Button
                            ID="btnUploadPic"
                            runat="server"
                            Text="Upload Picture"
                            CssClass="primary-button"
                            OnClick="btnUploadPic_Click" />

                    </div>

                </section>


                <!-- PROFILE BANNER -->
                <section class="settings-card">
                    <div class="card-heading"><span class="card-icon">▧</span>
                        <div><h2>Profile Banner</h2><p>This banner appears at the top of your profile in Channels.</p></div>
                    </div>
                    <asp:Image ID="imgBanner" runat="server" CssClass="profile-banner-preview" Visible="false" />
                    <div class="field"><label>Choose a banner image</label>
                        <asp:FileUpload ID="fileBanner" runat="server" />
                        <p class="helper">JPG, PNG, GIF or WebP. Maximum 5 MB.</p>
                    </div>
                    <asp:Button ID="btnUploadBanner" runat="server" Text="Upload Banner"
                        CssClass="primary-button" OnClick="btnUploadBanner_Click" />
                </section>

                <!-- ACADEMIC INFORMATION -->

                <section class="settings-card">

                    <div class="card-heading">
                        <span class="card-icon">🎓</span>

                        <div>
                            <h2>Academic Information</h2>

                            <p>
                                Add your major and academic year.
                            </p>
                        </div>
                    </div>

                    <p class="academic-note">
                        Choose your academic information below.
                        Your selections will appear as badges
                        in the preview.
                    </p>

                    <div class="field-grid">

                        <!-- MAJOR DROPDOWN -->

                        <div class="field">

                            <label>Major / Program</label>

                            <asp:DropDownList
                                ID="ddlMajor"
                                runat="server"
                                onchange="updateBadges()">

                                <asp:ListItem
                                    Text="Select your major"
                                    Value="" />

                                <asp:ListItem
                                    Text="Information Systems"
                                    Value="Information Systems" />

                                <asp:ListItem
                                    Text="Computer Science"
                                    Value="Computer Science" />

                                <asp:ListItem
                                    Text="Cybersecurity"
                                    Value="Cybersecurity" />

                                <asp:ListItem
                                    Text="Business Administration"
                                    Value="Business Administration" />

                                <asp:ListItem
                                    Text="Accounting"
                                    Value="Accounting" />

                                <asp:ListItem
                                    Text="Engineering"
                                    Value="Engineering" />

                                <asp:ListItem
                                    Text="Psychology"
                                    Value="Psychology" />

                                <asp:ListItem
                                    Text="Other"
                                    Value="Other" />

                            </asp:DropDownList>

                        </div>

                        <!-- YEAR DROPDOWN -->

                        <div class="field">

                            <label>Academic Year</label>

                            <asp:DropDownList
                                ID="ddlYear"
                                runat="server"
                                onchange="updateBadges()">

                                <asp:ListItem
                                    Text="Select your year"
                                    Value="" />

                                <asp:ListItem
                                    Text="Freshman"
                                    Value="Freshman" />

                                <asp:ListItem
                                    Text="Sophomore"
                                    Value="Sophomore" />

                                <asp:ListItem
                                    Text="Junior"
                                    Value="Junior" />

                                <asp:ListItem
                                    Text="Senior"
                                    Value="Senior" />

                                <asp:ListItem
                                    Text="Graduate Student"
                                    Value="Graduate Student" />

                            </asp:DropDownList>

                        </div>

                    </div>

                    <!-- BADGE PREVIEW -->

                    <h3 class="settings-badge-heading">
                        Badge Preview
                    </h3>

                    <div class="badge-preview">

                        <span id="majorPreview"
                            class="profile-badge">
                            Major not selected
                        </span>

                        <span id="yearPreview"
                            class="profile-badge year">
                            Year not selected
                        </span>

                    </div>

                    <p class="helper">
                        This preview updates when you
                        change your selections.
                    </p>

                </section>

                <!-- BIO AND STATUS -->

                <section class="settings-card">

                    <div class="card-heading">

                        <span class="card-icon">✎</span>

                        <div>
                            <h2>About You</h2>

                            <p>
                                Tell other students a little
                                about yourself.
                            </p>
                        </div>

                    </div>

                    <div class="field">

                        <label>Bio</label>

                        <asp:TextBox
                            ID="txtBio"
                            runat="server"
                            TextMode="MultiLine"
                            Rows="6" />

                        <p class="helper">
                            Write a short introduction
                            for your profile.
                        </p>

                    </div>

                    <div class="field">

                        <label>Status</label>

                        <asp:TextBox
                            ID="txtStatus"
                            runat="server" />

                        <p class="helper">
                            Share a quick update.
                        </p>

                    </div>

                    <asp:Button
                        ID="btnSaveProfile"
                        runat="server"
                        Text="Save Profile"
                        CssClass="primary-button"
                        OnClick="btnSaveProfile_Click" />

                </section>

            </div>

        </main>

    </div>

    <!-- DELETE CONFIRMATION POPUP -->

    <div id="deletePopup"
        class="popup-overlay">

        <div class="popup-card">

            <h2>Delete Account</h2>

            <p>
                Are you sure you want to delete your account?
            </p>

            <div class="warning-box">

                <strong>
                    This action cannot be undone.
                </strong>

                <p>
                    Deleting your account will permanently
                    remove your account data.
                </p>

            </div>

            <div class="popup-actions">

                <asp:Button
                    ID="btnCancelDelete"
                    runat="server"
                    Text="Cancel"
                    CssClass="outline-button"
                    UseSubmitBehavior="false"
                    OnClientClick="closeDeletePopup(); return false;" />

                <asp:Button
                    ID="btnProceedDelete"
                    runat="server"
                    Text="Proceed with Deletion"
                    CssClass="danger-button"
                    OnClick="btnProceedDelete_Click" />

            </div>

        </div>

    </div>

</form>
</body>
</html>
