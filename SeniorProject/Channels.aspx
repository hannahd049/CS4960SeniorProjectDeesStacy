<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Channels.aspx.cs" Inherits="SeniorProject.Channels" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Channels</title>
    <meta name="channels-version" content="20261129" />
    
        <link rel="stylesheet" href="StyleSheet.css?v=9" />
</head>
    <body class="channels-page">
        <form id="form1" runat="server">
            <header class="topbar">
                <a class="brand" href="HomePage.aspx">Channels</a>
                <nav class="toplinks" aria-label="Website navigation">
                    <a href="HomePage.aspx">Home</a>
                    <a class="active" href="Channels.aspx">Channels</a>
                    <a href="AccountSettings.aspx">Settings</a>
                    <div class="account-dropdown" id="accountDropdown">
                        <button type="button" class="account-button" id="accountButton"
                            aria-expanded="false" aria-controls="accountMenu">
                            Hi, <%= HttpUtility.HtmlEncode(string.IsNullOrWhiteSpace(ChatFirstName) ? ChatUsername : ChatFirstName) %>
                        </button>
                        <div class="account-menu" id="accountMenu" hidden>
                            <asp:LinkButton ID="btnLogout" runat="server" CssClass="logout-link"
                                OnClick="btnLogout_Click" CausesValidation="false">Logout</asp:LinkButton>
                        </div>
                    </div>
                </nav>
            </header>
            <div class="shell">
                <nav class="rail" aria-label="Sections">
                    <button type="button" class="active" data-view="chat" title="Chat" aria-label="Chat"><svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 11.5a8.4 8.4 0 0 1-9 8.5 10 10 0 0 1-4-.8L3 21l1.8-5A8.5 8.5 0 1 1 21 11.5Z"/></svg></button>
                    <button type="button" data-view="announcements" title="Announcements" aria-label="Announcements"><svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m3 11 18-5v12L3 13zM7 14l2 6h4l-2-5M3 11v2"/></svg></button>
                    <button type="button" class="rail-bottom" data-view="safety" title="Community safety" aria-label="Community safety"><svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 22s8-4 8-11V5l-8-3-8 3v6c0 7 8 11 8 11Z"/><path d="m9 12 2 2 4-4"/></svg></button>
                </nav>
                <aside class="side">
                    <div>
                        <h2 id="sideTitle">Channels</h2>
                        <p id="sideDescription" class="side-sub">Your space to connect and share.</p>
                    </div>
                    <div id="channelSide">
                        <div class="side-heading">
                            <span>Your channels</span>
                            <button class="icon-add" type="button" onclick="openModal('channel')" title="Create channel" aria-label="Create channel">+</button>
                        </div>
                        <div id="channelList" class="channel-list"></div>
                        <div id="invitationInbox" class="invitation-inbox"></div>
                    </div>
                </aside>
                <main class="main">
                    <section class="view active" id="chatView">
                        <div id="chatEmpty" class="chat-empty">
                            <div class="center-empty">
                                <div class="empty-symbol">&#9993;</div>
                                <h2>Start your first channel</h2>
                                <p>Create a space for conversations, questions, and ideas. Your channels will appear in the sidebar.</p>
                            </div>
                        </div>
                        <div id="chatRoom" class="chat-layout" style="display:none">
                            <div class="discord-chat-top">
                                <span class="chat-channel-label" id="chatChannelLabel">Channel</span>
                                <span class="chat-channel-desc" id="chatChannelDescription"></span>
                                <button class="outline channel-invite" type="button" onclick="openInvites()">Invite Members</button>
                                <div class="chat-search-wrap">
                                    <span>&#8981;</span>
                                    <input id="chatSearch" type="search" placeholder="Search messages" aria-label="Search messages" oninput="searchMessages()"/>
                                </div>
                            </div>
                            <div class="discord-chat-body">
                                <div class="discord-chat-center">
                                    <div id="messages" class="chat-messages"></div>
                                    <div id="replyPreview" class="attachment-preview" style="display:none">
                                        <span id="replyName"></span>
                                        <button class="tool-button" type="button" onclick="clearReply()">Cancel reply</button>
                                    </div>
                                    <div id="attachmentPreview" class="attachment-preview" style="display:none">
                                        <span id="attachmentName"></span>
                                        <button class="tool-button" type="button" onclick="clearAttachment()">Remove</button>
                                    </div>
                                    <div class="composer">
                                        <input id="filePicker" type="file" accept=".png,.jpg,.jpeg,.gif,.webp,.pdf,.txt,.docx,.xlsx,.mp3,.wav,.mp4,.webm" hidden onchange="selectAttachment(this)"/>
                                        <button class="tool-button" type="button" title="Attach file" onclick="document.getElementById('filePicker').click()">&#65291; Attach</button>
                                        <input id="messageInput" type="text" maxlength="1000" placeholder="Write a message..." aria-label="Message" onkeydown="if(event.key==='Enter'){event.preventDefault();sendMessage();}"/>
                                        <button class="primary" type="button" onclick="sendMessage()">Send</button>
                                    </div>
                                </div>
                                <aside class="discord-members">
                                    <div class="members-heading">MEMBERS</div>
                                    <div id="channelMembers" class="members-list"></div>
                                </aside>
                            </div>
                        </div>
                    </section>
                    <section class="view" id="announcementsView">
                        <div class="main-head">
                            <div>
                                <h1>Announcements</h1>
                                <p>Updates and reminders shared by students.</p>
                            </div>
                            <button class="primary" type="button" onclick="openModal('announcement')">+ New Announcement</button>
                        </div>
                        <div class="content">
                            <div class="section-intro">
                                <h2>Stay up to date</h2>
                                <p>Read announcements from other students and manage your own posts.</p>
                            </div>
                            <div id="announcementList" class="post-list"></div>
                        </div>
                    </section>
                    <section class="view" id="safetyView">
                        <div class="main-head">
                            <div>
                                <h1>Community Safety</h1>
                                <p>Helping keep conversations respectful.</p>
                            </div>
                        </div>
                        <div class="content">
                            <div class="section-intro">
                                <h2>Reporting &amp; Moderation</h2>
                                <p>Use the Report option on a message to flag content for review.</p>
                            </div>
                            <div class="safety-guidelines">
                                <h3>Community guidelines</h3>
                                <div class="safety-grid">
                                    <div><strong>Respect other students</strong><p>No harassment, bullying or discrimination.</p></div>
                                    <div><strong>Protect personal information</strong><p>Do not share another student's private information.</p></div>
                                    <div><strong>Keep conversations appropriate</strong><p>Avoid spam, threats and inappropriate content.</p></div>
                                    <div><strong>Report harmful behavior</strong><p>Flag messages that violate community guidelines.</p></div>
                                </div>
                            </div>
                            <div id="safetyReports" class="post-list" style="margin-top:24px"></div>
                        </div>
                    </section>
                </main>
            </div>
            <div class="modal-backdrop" id="modalBackdrop" role="presentation" onclick="if(event.target===this)closeModal()">
                <div class="modal" role="dialog" aria-modal="true" aria-labelledby="modalTitle">
                    <div class="modal-top">
                        <h2 id="modalTitle">Create</h2>
                        <button type="button" class="close" onclick="closeModal()" aria-label="Close">&#215;</button>
                    </div>
                    <div id="modalFields"></div>
                    <p id="modalHint" class="field-hint" style="display:none"></p>
                    <div class="modal-actions" id="modalActions">
                        <button type="button" class="primary" id="modalSave" onclick="saveModal()">Create</button>
                    </div>
                </div>
            </div>
        </form>
        <div id="channelsUserConfig" hidden
     data-email="<%= HttpUtility.HtmlAttributeEncode(Convert.ToString(Session["UserEmail"])) %>"
     data-username="<%= HttpUtility.HtmlAttributeEncode(ChatUsername) %>"
     data-avatar="<%= HttpUtility.HtmlAttributeEncode(ChatAvatarUrl) %>"></div>
        <div id="channelToasts"></div>
        <script src="Scripts/ChannelsUpdated.js?v=20261129-nav3"></script>
    <script>
(function () {
    const dropdown = document.getElementById('accountDropdown');
    const button = document.getElementById('accountButton');
    const menu = document.getElementById('accountMenu');
    function setOpen(open) {
        menu.hidden = !open;
        button.setAttribute('aria-expanded', String(open));
    }
    button.addEventListener('click', function () { setOpen(menu.hidden); });
    document.addEventListener('click', function (event) {
        if (!dropdown.contains(event.target)) setOpen(false);
    });
    document.addEventListener('keydown', function (event) {
        if (event.key === 'Escape' && !menu.hidden) { setOpen(false); button.focus(); }
    });
})();
</script>
</body>
</html>
