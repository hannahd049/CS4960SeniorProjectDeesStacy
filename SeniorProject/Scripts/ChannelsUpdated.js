// @ts-nocheck
(function () {
    'use strict';
    console.info('Channels updated version 20261129 loaded');
    const byId = id => document.getElementById(id);
    const make = (tag, cls, text) => {
        const e = document.createElement(tag);
        if (cls)
            e.className = cls;
        if (text !== undefined)
            e.textContent = text;
        return e;
    };
    const config = document.getElementById('channelsUserConfig').dataset;
    const me = { email: config.email || '', username: config.username || '', avatar: config.avatar || '' };
    let channels = [], invites = [], messages = [], members = [], announcements = [];
    let selected = null, reply = null, file = null, modalAction = null, activeView = 'chat';
    async function api(op, data = {}, upload = null) {
        const f = new FormData();
        f.append('op', op);
        Object.keys(data).forEach(k => f.append(k, data[k] === null ? '' : data[k]));
        if (upload)
            f.append('file', upload);
        const res = await fetch('ChannelsApi.ashx', { method: 'POST', body: f, credentials: 'same-origin' });
        let result;
        try {
            result = await res.json();
        }
        catch (e) {
            throw Error('Server did not return JSON. Check ChannelsApi.ashx and your SQL tables.');
        }
        if (!res.ok || !result.ok)
            throw Error(result.error || 'Request failed.');
        return result.data;
    }
    function toast(message, title = 'Something went wrong', kind = 'error') {
        const region = byId('channelToasts');
        const item = make('div', 'channel-toast toast-' + kind);
        item.setAttribute('role', kind === 'error' ? 'alert' : 'status');
        const copy = make('div', 'toast-copy');
        copy.append(make('strong', '', title), make('div', '', message));
        const close = btn('\u00d7', () => item.remove(), 'toast-close');
        close.setAttribute('aria-label', 'Dismiss notification');
        item.append(copy, close);
        region.append(item);
        setTimeout(() => item.remove(), 5000);
    }
    function error(e) {
        toast(e.message || String(e));
    }
    function formatTime(value) {
        return new Date(value).toLocaleTimeString('en-US', {
            hour: 'numeric', minute: '2-digit', hour12: true
        });
    }
    function formatDateTime(value) {
        return new Date(value).toLocaleDateString('en-US') + ', ' + formatTime(value);
    }
    function formatDate(value) {
        return new Date(value).toLocaleDateString('en-US', {
            month: 'long', day: 'numeric', year: 'numeric'
        });
    }
    function btn(label, fn, cls = 'outline') {
        const b = make('button', cls, label);
        b.type = 'button';
        b.onclick = fn;
        return b;
    }
    function notice(title, body) {
        const e = make('div', 'notice');
        e.append(make('strong', '', title), document.createTextNode(body));
        return e;
    }
    function openDialog(title, fields, saveLabel, onSave, danger = false) {
        const area = byId('modalFields');
        area.replaceChildren();
        byId('modalTitle').textContent = title;
        const controls = {};
        fields.forEach(f => {
            const label = make('label', 'field');
            label.append(make('span', '', f.label));
            const input = make(f.multiline ? 'textarea' : f.select ? 'select' : 'input');
            input.id = 'dlg_' + f.id;
            if (!f.multiline && !f.select)
                input.type = 'text';
            if (f.select)
                f.options.forEach(o => {
                    const opt = make('option', '', o.label);
                    opt.value = o.value;
                    input.append(opt);
                });
            input.value = f.value || '';
            if (f.maxlength) input.maxLength = f.maxlength;
            input.placeholder = f.placeholder || '';
            label.append(input);
            area.append(label);
            controls[f.id] = input;
        });
        const save = byId('modalSave');
        save.textContent = saveLabel;
        save.classList.toggle('danger-action', danger);
        byId('modalActions').style.display = 'flex';
        modalAction = async () => {
            const values = {};
            for (const f of fields) {
                values[f.id] = controls[f.id].value.trim();
                if (!f.optional && !values[f.id]) {
                    controls[f.id].focus();
                    return;
                }
            }
            save.disabled = true;
            try {
                await onSave(values);
                closeModal();
            }
            catch (e) {
                error(e);
            }
            finally {
                save.disabled = false;
            }
        };
        byId('modalBackdrop').classList.add('open');
        (Object.values(controls)[0] || save).focus();
    }
    function infoDialog(title, build) {
        byId('modalTitle').textContent = title;
        const a = byId('modalFields');
        a.replaceChildren();
        byId('modalActions').style.display = 'none';
        modalAction = null;
        build(a);
        byId('modalBackdrop').classList.add('open');
    }
    window.closeModal = () => {
        byId('modalBackdrop').classList.remove('open');
        byId('modalActions').style.display = 'flex';
        modalAction = null;
    };
    window.saveModal = () => {
        if (modalAction)
            modalAction();
    };
    document.addEventListener('keydown', e => {
        if (e.key === 'Escape')
            closeModal();
    });
    function showView(v) {
        activeView = v;
        document.querySelector('.shell').classList.toggle('no-channel-sidebar', v !== 'chat');
        document.querySelectorAll('.rail button[data-view]').forEach(b => b.classList.toggle('active', b.dataset.view === v));
        document.querySelectorAll('.view').forEach(el => el.classList.toggle('active', el.id === v + 'View'));
        byId('sideTitle').textContent = ({ chat: 'Channels', announcements: 'Announcements', safety: 'Community Safety' })[v];
        byId('sideDescription').textContent = ({ chat: 'Your space to connect and share.', announcements: 'Stay informed about your community.', safety: 'Help keep your community safe and respectful.' })[v];
        byId('channelSide').style.display = v === 'chat' ? 'block' : 'none';
        if (v === 'announcements') loadAnnouncements().catch(error);
        if (v === 'safety') loadSafety().catch(error);
    }
    document.querySelectorAll('.rail button[data-view]').forEach(b => b.addEventListener('click', () => showView(b.dataset.view)));
    async function refresh(keep = true) {
        const data = await api('bootstrap');
        channels = data.channels;
        invites = data.invites;
        if (!keep || !channels.some(c => c.id === selected)) {
            selected = channels.length ? channels[0].id : null;
        }
        renderSidebar();
        await loadRoom();
    }
    function renderSidebar() {
        const list = byId('channelList');
        list.replaceChildren();
        if (!channels.length)
            list.append(notice('No channels yet', 'Create a channel to get started.'));
        channels.forEach(c => {
            const row = make('div', 'channel-row');
            row.append(btn(c.name, () => selectRoom(c.id), 'channel' + (selected === c.id ? ' selected' : '')));
            row.append(btn('\u22ef', () => channelSettings(c), 'channel-options'));
            list.append(row);
        });
        const inbox = byId('invitationInbox');
        inbox.replaceChildren();
        if (invites.length) {
            inbox.append(make('h4', '', 'INVITATIONS'));
            invites.forEach(i => {
                const box = make('div', 'invitation-item');
                box.append(make('div', '', i.channelName + ' \u00b7 from ' + (i.invitedBy || 'a student')));
                box.append(btn('Accept', () => respond(i.id, 'accept'), 'primary'), btn('Decline', () => respond(i.id, 'decline'), 'outline'));
                inbox.append(box);
            });
        }
    }
    async function respond(id, decision) {
        try {
            await api('respond', { invitation: id, decision });
            await refresh(false);
        }
        catch (e) {
            error(e);
        }
    }
    async function selectRoom(id) {
        selected = id;
        reply = null;
        clearReply();
        renderSidebar();
        await loadRoom();
        showView('chat');
    }
    async function loadRoom() {
        const c = channels.find(c => c.id === selected);
        byId('chatEmpty').style.display = c ? 'none' : 'flex';
        byId('chatRoom').style.display = c ? 'flex' : 'none';
        if (!c)
            return;
        byId('chatChannelLabel').textContent = c.name;
        byId('chatChannelDescription').textContent = c.description || '';
        try {
            const results = await Promise.all([api('messages', { channel: c.id }), api('members', { channel: c.id })]);
            messages = results[0].reverse();
            members = results[1];
            renderMessages();
            renderMembers();
        }
        catch (e) {
            error(e);
        }
    }
    function renderMembers() {
        const list = byId('channelMembers');
        list.replaceChildren();
        members.forEach(m => {
            const row = make('div', 'discord-member');
            const pic = make('img', 'discord-avatar');
            pic.src = m.picture ? 'Images/' + encodeURIComponent(m.picture) : me.avatar;
            pic.alt = '';
            row.append(pic, make('span', 'discord-member-name', m.username));
            list.append(row);
        });
    }
    function avatarFor(m) {
        const pic = make('img', 'discord-avatar profile-clickable');
        pic.src = m.picture ? 'Images/' + encodeURIComponent(m.picture) : me.avatar;
        pic.alt = m.username + ' profile';
        pic.tabIndex = 0;
        pic.setAttribute('role', 'button');
        pic.onclick = () => profile(m);
        pic.onkeydown = e => {
            if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                profile(m);
            }
        };
        return pic;
    }
    function profile(m) {
        infoDialog('Student Profile', area => {
            const card = make('div', 'student-profile-card');
            const banner = make('div', 'student-profile-banner');
            if (m.banner)
                banner.style.backgroundImage = 'url("Images/' + encodeURIComponent(m.banner) + '")';
            card.append(banner);
            const pic = avatarFor(m);
            pic.onclick = null;
            pic.onkeydown = null;
            pic.classList.add('student-profile-avatar');
            card.append(pic);
            const body = make('div', 'student-profile-info');
            body.append(make('h2', 'student-profile-name', m.username));
            const badges = make('div', 'profile-badges');
            if (channels.find(c => c.id === selected)?.ownerEmail === m.authorEmail)
                badges.append(make('span', 'role-badge', '\u265b Owner'));
            if (m.major)
                badges.append(make('span', 'custom-badge', '\ud83c\udf93 ' + m.major));
            if (m.academicYear)
                badges.append(make('span', 'custom-badge', '\ud83d\udcda ' + m.academicYear));
            body.append(badges);
            if (m.memberSince)
                body.append(make('h4', 'profile-section-title', 'MEMBER SINCE'), make('p', 'profile-section-text', formatDate(m.memberSince)));
            if (m.status)
                body.append(make('h4', 'profile-section-title', 'STATUS'), make('p', 'profile-section-text', m.status));
            if (m.bio)
                body.append(make('h4', 'profile-section-title', 'ABOUT ME'), make('p', 'profile-section-text', m.bio));
            card.append(body);
            area.append(card);
        });
    }
    function renderMessages() {
        const list = byId('messages');
        list.replaceChildren();
        const visible = messages;
        if (!visible.length)
            list.append(notice('No messages yet', 'Start the conversation.'));
        visible.forEach(m => {
            const item = make('div', 'discord-message message');
            item.append(avatarFor(m));
            const content = make('div', 'discord-message-content');
            const meta = make('div', 'discord-message-meta');
            const name = make('span', 'discord-author', m.username);
            if (channels.find(c => c.id === selected)?.ownerEmail === m.authorEmail)
                name.classList.add('owner-name');
            meta.append(name, make('span', 'discord-timestamp', formatTime(m.createdAt)));
            if (m.editedAt) {
                const edited = make('span', 'message-edited', '(edited)');
                edited.title = 'Edited ' + formatDateTime(m.editedAt);
                meta.append(edited);
            }
            content.append(meta);
            if (m.replyToId) {
                const original = m.replyText || m.replyAttachmentName || 'Original message deleted';
                content.append(make('div', 'discord-reply-context', '\u21b3 ' + (m.replyUsername ? m.replyUsername + ': ' : '') + (m.replyText ? m.replyText : (m.replyAttachmentName ? '\ud83d\udcce ' + m.replyAttachmentName : original)).slice(0, 120)));
            }
            if (m.body)
                content.append(make('p', '', m.body));
            if (m.attachmentPath) {
                const url = m.attachmentPath.split('/').map(encodeURIComponent).join('/');
                const type = m.attachmentMime || '';
                let preview;
                if (type.startsWith('image/')) {
                    preview = make('img', 'chat-upload-image');
                    preview.alt = m.attachmentName;
                    preview.src = url;
                }
                else if (type.startsWith('video/')) {
                    preview = make('video', 'chat-upload-video');
                    preview.src = url;
                    preview.controls = true;
                }
                else if (type.startsWith('audio/')) {
                    preview = make('audio', 'chat-upload-audio');
                    preview.src = url;
                    preview.controls = true;
                }
                else {
                    preview = make('a', 'attachment-pill', '\ud83d\udcce ' + m.attachmentName);
                    preview.href = url;
                    preview.target = '_blank';
                    preview.rel = 'noopener noreferrer';
                }
                content.append(preview);
            }
            const actions = make('div', 'discord-message-actions');
            actions.append(btn('Reply', () => {
                reply = m;
                byId('replyName').textContent = 'Replying to ' + m.username + ': ' + (m.body || m.attachmentName || 'Attachment').slice(0, 80);
                byId('replyPreview').style.display = 'flex';
                byId('messageInput').focus();
            }, ''));
            if (m.authorEmail.toLowerCase() === me.email.toLowerCase()) {
                actions.append(btn('Edit', () => openDialog('Edit Message', [{ id: 'body', label: 'Message', value: m.body, multiline: true }], 'Save Changes', async (v) => {
                    await api('editMessage', { message: m.id, body: v.body });
                    await loadRoom();
                }), ''));
                actions.append(btn('Delete', () => confirmAction('Delete Message?', 'This message will be removed.', async () => {
                    await api('deleteMessage', { message: m.id });
                    await loadRoom();
                }), ''));
            }
            if (m.authorEmail.toLowerCase() !== me.email.toLowerCase())
                actions.append(btn('Report', () => reportMessage(m), ''));
            content.append(actions);
            item.append(content);
            list.append(item);
        });
        searchMessages();
        list.scrollTop = list.scrollHeight;
    }
    function confirmAction(title, description, fn, label = 'Delete') {
        openDialog(title, [], label, fn, true);
        byId('modalFields').append(make('p', 'confirm-copy', description));
    }
    window.searchMessages = () => {
        const q = byId('chatSearch').value.trim().toLowerCase();
        byId('messages').querySelectorAll('.message').forEach(n => {
            n.style.display = n.textContent.toLowerCase().includes(q) ? '' : 'none';
        });
    };
    window.clearReply = () => {
        reply = null;
        byId('replyPreview').style.display = 'none';
    };
    window.clearAttachment = () => {
        file = null;
        byId('filePicker').value = '';
        byId('attachmentPreview').style.display = 'none';
    };
    window.selectAttachment = input => {
        file = input.files[0] || null;
        if (!file)
            return;
        const allowed = /\.(png|jpe?g|gif|webp|pdf|txt|docx|xlsx|mp3|wav|mp4|webm)$/i;
        if (!allowed.test(file.name)) {
            toast('Choose a supported image, video, audio or document file.', 'Unsupported file type');
            clearAttachment();
            return;
        }
        if (file.size > 10 * 1024 * 1024) {
            error(Error('Maximum file size is 10 MB.'));
            clearAttachment();
            return;
        }
        const label = byId('attachmentName');
        label.replaceChildren();
        if (file.type.startsWith('image/')) {
            const img = make('img', 'upload-thumbnail');
            img.src = URL.createObjectURL(file);
            img.onload = () => URL.revokeObjectURL(img.src);
            label.append(img);
        }
        label.append(document.createTextNode(file.name));
        byId('attachmentPreview').style.display = 'flex';
    };
    window.sendMessage = async () => {
        const body = byId('messageInput').value.trim();
        if (!selected || (!body && !file))
            return;
        const send = byId('messageInput');
        send.disabled = true;
        try {
            await api('send', { channel: selected, body, reply: reply ? reply.id : 0 }, file);
            send.value = '';
            clearReply();
            clearAttachment();
            await loadRoom();
        }
        catch (e) {
            error(e);
        }
        finally {
            send.disabled = false;
            send.focus();
        }
    };
    window.openModal = type => {
        if (type === 'channel')
            openDialog('Create a Channel', [{ id: 'name', label: 'Channel name', placeholder: 'Enter channel name' }, { id: 'description', label: 'Description (optional)', optional: true, multiline: true }], 'Create', async (v) => {
                const result = await api('createChannel', v);
                await refresh();
                await selectRoom(result.id);
            });
        else if (type === 'announcement')
            openDialog('New Announcement', [{ id: 'title', label: 'Title', maxlength: 150 }, { id: 'body', label: 'Details', multiline: true, maxlength: 2000 }], 'Create', async (v) => {
                await api('createAnnouncement', v);
                await loadAnnouncements();
            });
    };
    function channelSettings(c) {
        infoDialog('Channel Settings', area => {
            area.append(make('p', '', c.description || 'No description'));
            const actions = make('div', 'post-actions');
            if (c.isOwner) {
                actions.append(btn('Manage Members', () => manageMembers(c)));
                actions.append(btn('Delete Channel', () => confirmAction('Delete Channel?',
                    'This permanently deletes ' + c.name + ' and its messages and invitations.', async () => {
                        await api('deleteChannel', { channel: c.id });
                        clearReply(); clearAttachment();
                        await refresh();
                    }), 'danger-action primary'));
            } else {
                actions.append(btn('Leave Channel', () => confirmAction('Leave Channel?',
                    'You will need a new invitation to rejoin ' + c.name + '.', async () => {
                        await api('leaveChannel', { channel: c.id });
                        clearReply(); clearAttachment();
                        await refresh();
                    }, 'Leave'), 'danger-action primary'));
            }
            area.append(actions);
        });
    }

    async function manageMembers(c) {
        try {
            const people = await api('members', { channel: c.id });
            infoDialog('Manage Members', area => {
                people.forEach(person => {
                    const row = make('div', 'invite-person');
                    row.append(make('span', '', person.username));
                    if (person.role === 'Owner' || person.email.toLowerCase() === me.email.toLowerCase()) {
                        row.append(make('span', 'role-badge', 'Owner'));
                    } else {
                        row.append(btn('Remove', () => confirmAction('Remove Member?',
                            'Remove ' + person.username + ' from ' + c.name + '?', async () => {
                                await api('removeMember', { channel: c.id, email: person.email });
                                await loadRoom();
                            }, 'Remove')));
                    }
                    area.append(row);
                });
            });
        } catch (e) { error(e); }
    }

    function reportMessage(m) {
        const reasons = ['Harassment', 'Hate speech', 'Spam', 'Inappropriate content', 'Threats', 'Other'];
        openDialog('Report Message', [
            { id: 'reason', label: 'Reason', select: true, options: [{ label: 'Select a reason', value: '' }, ...reasons.map(r => ({ label: r, value: r }))] },
            { id: 'details', label: 'Additional details (optional)', multiline: true, optional: true, maxlength: 1000 }
        ], 'Submit Report', async v => {
            await api('reportMessage', { message: m.id, ...v });
            toast('You can check its status in Community Safety.', 'Report submitted', 'success');
        });
    }

    let safetyData = null;
    let safetyStatus = 'All';
    let safetySearch = '';
    const knownReportStatuses = new Map();
    let safetyBusy = false;

    async function loadSafety() {
        const data = await api('safetyReports');
        data.reports.filter(r => r.own).forEach(r => {
            const previous = knownReportStatuses.get(r.id);
            if (previous === 'Pending' && ['Resolved', 'Dismissed'].includes(r.status)) {
                toast(r.reason + ' report: ' + r.status, 'Report reviewed', 'success');
            }
            knownReportStatuses.set(r.id, r.status);
        });
        safetyData = data;
        if (activeView === 'safety') renderSafety();
    }

    function renderSafety() {
        const list = byId('safetyReports');
        const data = safetyData;
        if (!data) return;
        list.replaceChildren(make('h2', '', data.admin ? 'Moderation queue' : 'My reports'));
        const stats = make('div', 'safety-stats');
        ['Total', 'Pending', 'Resolved', 'Dismissed', 'Withdrawn'].forEach(status => {
            const item = make('div', 'safety-stat');
            const count = status === 'Total' ? data.reports.length : data.reports.filter(r => r.status === status).length;
            item.append(make('span', 'safety-muted', status), make('strong', '', String(count)));
            stats.append(item);
        });
        list.append(stats);
        const tools = make('div', 'safety-tools');
        const search = make('input');
        search.type = 'search';
        search.placeholder = 'Search reports...';
        search.setAttribute('aria-label', 'Search reports');
        search.value = safetySearch;
        const filter = make('select');
        filter.setAttribute('aria-label', 'Filter reports by status');
        ['All', 'Pending', 'Resolved', 'Dismissed', 'Withdrawn'].forEach(status => {
            const option = make('option', '', status === 'All' ? 'All statuses' : status);
            option.value = status;
            filter.append(option);
        });
        filter.value = safetyStatus;
        tools.append(search, filter, btn('Refresh', () => loadSafety().catch(error)));
        list.append(tools);
        const results = make('div', 'post-list');
        list.append(results);
        function updateResults() {
            results.replaceChildren();
            const visible = data.reports.filter(r => (safetyStatus === 'All' || r.status === safetyStatus) &&
                [r.reason, r.channelName, r.author, r.details, r.body, r.reporter].join(' ').toLowerCase().includes(safetySearch.toLowerCase()));
            if (!visible.length) results.append(notice('No matching reports', 'Reports matching your filters will appear here.'));
            visible.forEach(r => {
                const card = make('article', 'safety-card');
                const head = make('div', 'safety-card-head');
                head.append(make('h3', '', r.reason), make('span', 'safety-status ' + r.status.toLowerCase(), r.status === 'Pending' ? 'Pending review' : r.status));
                card.append(head, make('p', 'safety-muted', r.channelName + ' \u00b7 ' + formatDateTime(r.createdAt)),
                    make('p', 'safety-muted', 'Reported user: ' + r.author), make('div', 'safety-quote', r.body || r.attachment || '(No message text)'));
                if (r.moderatorNote) card.append(make('p', 'safety-details', 'Moderator response: ' + r.moderatorNote));
                card.append(make('p', 'safety-muted', r.reviewedAt ? 'Reviewed ' + formatDateTime(r.reviewedAt) : r.withdrawnAt ? 'Withdrawn ' + formatDateTime(r.withdrawnAt) : 'Awaiting moderator review'));
                const actions = make('div', 'safety-actions');
                actions.append(btn('View details', () => infoDialog('Report details', area => {
                    [['Report', String(r.id)], ['Channel', r.channelName], ['Reported user', r.author], ['Reporter', data.admin ? r.reporter : null], ['Reason', r.reason], ['Details', r.details || 'None provided'], ['Message', r.body || '(No message text)'], ['Attachment', r.attachment], ['Status', r.status], ['Submitted', formatDateTime(r.createdAt)], ['Reviewed', r.reviewedAt ? formatDateTime(r.reviewedAt) : null], ['Moderator response', r.moderatorNote]].forEach(([label, value]) => {
                        if (value == null) return;
                        area.append(make('h4', 'profile-section-title', label), make('p', 'safety-details', value));
                    });
                })));
                if (r.status === 'Pending' && r.own) actions.append(btn('Withdraw report', () => confirmAction('Withdraw report?', 'This closes your pending report. You cannot submit another report for the same message.', async () => {
                    await api('withdrawReport', { id: r.id });
                    await loadSafety();
                    toast('Your report was withdrawn.', 'Report withdrawn', 'success');
                }, 'Withdraw')));
                if (r.status === 'Pending' && data.admin) ['Resolved', 'Dismissed'].forEach(status => actions.append(btn(status === 'Resolved' ? 'Resolve' : 'Dismiss', () => openDialog('Review report', [{ id: 'note', label: 'Response to student', multiline: true, maxlength: 1000 }], status === 'Resolved' ? 'Resolve' : 'Dismiss', async v => {
                    await api('reviewReport', { id: r.id, status, note: v.note });
                    await loadSafety();
                    toast('Report status updated.', 'Review saved', 'success');
                }))));
                card.append(actions);
                results.append(card);
            });
        }
        search.oninput = () => { safetySearch = search.value; updateResults(); };
        filter.onchange = () => { safetyStatus = filter.value; updateResults(); };
        updateResults();
    }

    async function checkReportUpdates() {
        if (safetyBusy || document.hidden) return;
        safetyBusy = true;
        try {
            if (activeView === 'safety' && byId('safetyReports').contains(document.activeElement)) return;
            await loadSafety();
        } catch (e) {
            console.warn('Report status check failed', e);
        } finally { safetyBusy = false; }
    }
    checkReportUpdates();
    setInterval(checkReportUpdates, 30000);

    window.openInvites = () => {
        const c = channels.find(x => x.id === selected);
        if (!c)
            return;
        if (!c.isOwner) {
            infoDialog('Invite Members', area => area.append(notice('Owner only', 'Ask the channel owner to invite students.')));
            return;
        }
        infoDialog('Invite Members', area => {
            const input = make('input');
            input.placeholder = 'Search registered usernames (2+ characters)';
            input.className = 'invite-search';
            area.append(input);
            const results = make('div', 'invite-results');
            area.append(results);
            let seq = 0;
            input.oninput = async () => {
                const n = ++seq;
                results.replaceChildren();
                if (input.value.trim().length < 2)
                    return;
                try {
                    const people = await api('searchUsers', { channel: c.id, term: input.value.trim() });
                    if (n !== seq)
                        return;
                    if (!people.length)
                        results.append(notice('No matches', 'Try another username.'));
                    people.forEach(p => {
                        const row = make('div', 'invite-person');
                        row.append(make('span', '', p.username));
                        row.append(btn('Invite', async () => {
                            try {
                                await api('invite', { channel: c.id, email: p.email });
                                row.replaceChildren(make('span', '', p.username + ' \u00b7 Invitation sent'));
                                toast('Your invitation was sent successfully.', 'Invitation sent', 'success');
                            }
                            catch (e) {
                                error(e);
                            }
                        }, 'primary'));
                        results.append(row);
                    });
                }
                catch (e) {
                    error(e);
                }
            };
            input.focus();
        });
    };
    async function loadAnnouncements() {
        announcements = await api('announcements');
        renderAnnouncements();
    }

    function renderAnnouncements() {
        const list = byId('announcementList');
        list.replaceChildren();
        if (!announcements.length) list.append(notice('No announcements yet', 'New announcements will appear here.'));
        announcements.forEach(a => {
            const card = make('article', 'post');
            card.append(make('h3', '', a.title), make('small', '', a.username + ' \u00b7 ' + formatDateTime(a.createdAt) + (a.editedAt ? ' (edited)' : '')), make('p', '', a.body));
            const actions = make('div', 'post-actions');
            if (a.own) {
                actions.append(btn('Edit', () => openDialog('Edit Announcement', [
                    { id: 'title', label: 'Title', value: a.title, maxlength: 150 },
                    { id: 'body', label: 'Details', value: a.body, multiline: true, maxlength: 2000 }
                ], 'Save Changes', async v => {
                    await api('editAnnouncement', { id: a.id, ...v });
                    await loadAnnouncements();
                })));
                actions.append(btn('Delete', () => confirmAction('Delete Announcement?', 'This removes the announcement for everyone.', async () => {
                    await api('deleteAnnouncement', { id: a.id });
                    await loadAnnouncements();
                })));
            } else {
                actions.append(btn('Dismiss', async () => {
                    try { await api('dismissAnnouncement', { id: a.id }); await loadAnnouncements(); }
                    catch (e) { error(e); }
                }));
            }
            card.append(actions);
            list.append(card);
        });
    }
    refresh().catch(error);
})();
