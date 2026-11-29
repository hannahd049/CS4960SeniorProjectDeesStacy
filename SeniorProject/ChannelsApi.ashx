<%@ WebHandler Language="C#" Class="SeniorProject.ChannelsApi" %>
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.SessionState;

namespace SeniorProject
{
 public class ChannelsApi : IHttpHandler, IRequiresSessionState
 {
  public bool IsReusable { get { return false; } }
  readonly JavaScriptSerializer json = new JavaScriptSerializer();
  string Email;
  SqlConnection Db() { return new SqlConnection(ConfigurationManager.ConnectionStrings["SeniorProjectConnection"].ConnectionString); }
  static SqlCommand Q(SqlConnection c, string sql, params object[] args) {
   var q=new SqlCommand(sql,c);
   for(int i=0;i<args.Length;i+=2) q.Parameters.AddWithValue((string)args[i],args[i+1]??DBNull.Value);
   return q;
  }
  static int Id(string value) { int n; if(!int.TryParse(value,out n)||n<1) throw new Exception("Invalid identifier."); return n; }
  static string Trim(string value,int max) { value=(value??"").Trim(); if(value.Length>max) throw new Exception("Text is too long."); return value; }
  static List<Dictionary<string,object>> Rows(SqlCommand cmd) {
   var list=new List<Dictionary<string,object>>();
   using(var r=cmd.ExecuteReader()) while(r.Read()) {
    var d=new Dictionary<string,object>(); for(int i=0;i<r.FieldCount;i++) d[r.GetName(i)]=r.IsDBNull(i)?null:(r.GetValue(i) is DateTime ? (object)((DateTime)r.GetValue(i)).ToString("yyyy-MM-ddTHH:mm:ssZ") : r.GetValue(i));
    list.Add(d);
   } return list;
  }
  static int Count(SqlConnection c,string sql,params object[] p) { using(var q=Q(c,sql,p)) return Convert.ToInt32(q.ExecuteScalar()); }
  static void Exec(SqlConnection c,string sql,params object[] p) { using(var q=Q(c,sql,p)) q.ExecuteNonQuery(); }
  void Member(SqlConnection c,int channel) { if(Count(c,"SELECT COUNT(*) FROM dbo.SPChannelMembers WHERE ChannelId=@c AND Email=@e","@c",channel,"@e",Email)==0) throw new Exception("You are not a member of this channel."); }
  void Owner(SqlConnection c,int channel) { if(Count(c,"SELECT COUNT(*) FROM dbo.SPChannels WHERE ChannelId=@c AND OwnerEmail=@e","@c",channel,"@e",Email)==0) throw new Exception("Only the channel owner can do that."); }
  string Param(HttpRequest r,string name) { return r.Form[name]??""; }
  public void ProcessRequest(HttpContext ctx) {
   ctx.Response.ContentType="application/json";
   ctx.Response.Cache.SetCacheability(HttpCacheability.NoCache);
   try {
    if(ctx.Session==null||ctx.Session["UserEmail"]==null) { ctx.Response.StatusCode=401; throw new Exception("Please log in again."); }
    if(ctx.Request.HttpMethod!="POST") { ctx.Response.StatusCode=405; throw new Exception("POST required."); }
    // Same-origin protection for authenticated form POSTs.
    var origin=ctx.Request.Headers["Origin"];
    if(!string.IsNullOrEmpty(origin) && !string.Equals(new Uri(origin).Authority,ctx.Request.Url.Authority,StringComparison.OrdinalIgnoreCase)) throw new Exception("Request origin rejected.");
    Email=ctx.Session["UserEmail"].ToString();
    using(var c=Db()) { c.Open(); ctx.Response.Write(json.Serialize(new {ok=true,data=Handle(c,ctx)})); }
   } catch(Exception ex) { ctx.Response.Write(json.Serialize(new {ok=false,error=ex.Message})); }
  }
  object Handle(SqlConnection c,HttpContext ctx) {
   var r=ctx.Request; string op=Param(r,"op");
   if(op=="bootstrap") {
    var channels=Rows(Q(c,@"SELECT c.ChannelId AS id,c.Name AS name,c.Description AS description,c.OwnerEmail AS ownerEmail,
     CASE WHEN c.OwnerEmail=@e THEN 1 ELSE 0 END AS isOwner
     FROM dbo.SPChannels c INNER JOIN dbo.SPChannelMembers m ON m.ChannelId=c.ChannelId AND m.Email=@e ORDER BY c.ChannelId DESC","@e",Email));
    var categories=Rows(Q(c,@"SELECT k.CategoryId AS id,k.ChannelId AS channelId,k.Name AS name FROM dbo.SPChannelCategories k
     JOIN dbo.SPChannelMembers m ON m.ChannelId=k.ChannelId AND m.Email=@e ORDER BY k.SortOrder,k.CategoryId","@e",Email));
    var invites=Rows(Q(c,@"SELECT i.InvitationId AS id,i.ChannelId AS channelId,c.Name AS channelName,u.Username AS invitedBy
     FROM dbo.SPChannelInvitations i JOIN dbo.SPChannels c ON c.ChannelId=i.ChannelId
     LEFT JOIN dbo.Users u ON u.Email=i.InvitedByEmail WHERE i.InvitedEmail=@e AND i.Status='Pending' ORDER BY i.InvitationId DESC","@e",Email));
    return new {channels,categories,invites};
   }
   if(op=="createChannel") {
    string name=Trim(Param(r,"name").TrimStart('#'),100),description=Trim(Param(r,"description"),500);
    if(name.Length==0) throw new Exception("Enter a channel name.");
    using(var tx=c.BeginTransaction()) {
     int id;
     using(var q=Q(c,"INSERT dbo.SPChannels(Name,Description,OwnerEmail) OUTPUT INSERTED.ChannelId VALUES(@n,@d,@e)","@n",name,"@d",description,"@e",Email)) { q.Transaction=tx; id=Convert.ToInt32(q.ExecuteScalar()); }
     using(var q=Q(c,"INSERT dbo.SPChannelMembers(ChannelId,Email,MemberRole) VALUES(@c,@e,'Owner')","@c",id,"@e",Email)) { q.Transaction=tx;q.ExecuteNonQuery(); }
     tx.Commit(); return new {id};
    }
   }
   if(op=="deleteChannel") {
    int channel=Id(Param(r,"channel"));Owner(c,channel);
    var paths=new List<string>();
    using(var q=Q(c,"SELECT AttachmentPath FROM dbo.SPChannelMessages WHERE ChannelId=@c AND AttachmentPath IS NOT NULL","@c",channel))
     using(var reader=q.ExecuteReader()) while(reader.Read()) paths.Add(reader.GetString(0));
    using(var tx=c.BeginTransaction()) {
     Action<string> run=sql=>{using(var q=Q(c,sql,"@c",channel)){q.Transaction=tx;q.ExecuteNonQuery();}};
     run("UPDATE dbo.SPChannelMessages SET ReplyToMessageId=NULL WHERE ChannelId=@c AND ReplyToMessageId IS NOT NULL");
     run("DELETE FROM dbo.SPChannelMessages WHERE ChannelId=@c");
     run("DELETE FROM dbo.SPChannelCategories WHERE ChannelId=@c");
     run("DELETE FROM dbo.SPChannelInvitations WHERE ChannelId=@c");
     run("DELETE FROM dbo.SPChannelMembers WHERE ChannelId=@c");
     run("DELETE FROM dbo.SPChannels WHERE ChannelId=@c");
     tx.Commit();
    }
    foreach(string path in paths) {
     try {if(path.StartsWith("ChannelUploads/",StringComparison.OrdinalIgnoreCase)) {
      string file=Path.GetFileName(path);string full=ctx.Server.MapPath("~/ChannelUploads/"+file);
      if(File.Exists(full))File.Delete(full);
     }} catch(IOException) {} catch(UnauthorizedAccessException) {}
    }
    return true;
   }
   if(op=="createCategory") {
    int channel=Id(Param(r,"channel"));Owner(c,channel);string name=Trim(Param(r,"name"),100);
    if(name.Length==0)throw new Exception("Enter a category name.");
    Exec(c,"INSERT dbo.SPChannelCategories(ChannelId,Name) VALUES(@c,@n)","@c",channel,"@n",name);return true;
   }
   if(op=="searchUsers") {
    int channel=Id(Param(r,"channel"));Owner(c,channel);string term=Trim(Param(r,"term"),60);
    if(term.Length<2) return new object[0];
    return Rows(Q(c,@"SELECT TOP 15 u.Username AS username,u.Email AS email FROM dbo.Users u
     WHERE u.Username LIKE @q AND u.Email<>@me
     AND NOT EXISTS(SELECT 1 FROM dbo.SPChannelMembers m WHERE m.ChannelId=@c AND m.Email=u.Email)
     ORDER BY u.Username","@q","%"+term.Replace("[","[[]").Replace("%","[%]").Replace("_","[_]")+"%","@me",Email,"@c",channel));
   }
   if(op=="invite") {
    int channel=Id(Param(r,"channel"));Owner(c,channel);string target=Trim(Param(r,"email"),256);
    if(Count(c,"SELECT COUNT(*) FROM dbo.Users WHERE Email=@e","@e",target)==0)throw new Exception("User not found.");
    if(Count(c,"SELECT COUNT(*) FROM dbo.SPChannelMembers WHERE ChannelId=@c AND Email=@e","@c",channel,"@e",target)>0)throw new Exception("Already a member.");
    Exec(c,@"IF EXISTS(SELECT 1 FROM dbo.SPChannelInvitations WHERE ChannelId=@c AND InvitedEmail=@e)
      UPDATE dbo.SPChannelInvitations SET Status='Pending',InvitedByEmail=@by,CreatedAt=SYSUTCDATETIME(),RespondedAt=NULL WHERE ChannelId=@c AND InvitedEmail=@e
     ELSE INSERT dbo.SPChannelInvitations(ChannelId,InvitedEmail,InvitedByEmail) VALUES(@c,@e,@by)","@c",channel,"@e",target,"@by",Email);
    return true;
   }
   if(op=="respond") {
    int invite=Id(Param(r,"invitation"));bool accept=Param(r,"decision")=="accept";
    using(var tx=c.BeginTransaction()) {
     int channel;
     using(var q=Q(c,"SELECT ChannelId FROM dbo.SPChannelInvitations WITH(UPDLOCK) WHERE InvitationId=@i AND InvitedEmail=@e AND Status='Pending'","@i",invite,"@e",Email)) {q.Transaction=tx;var v=q.ExecuteScalar();if(v==null)throw new Exception("Invitation is no longer pending.");channel=Convert.ToInt32(v);}
     if(accept) using(var q=Q(c,"IF NOT EXISTS(SELECT 1 FROM dbo.SPChannelMembers WHERE ChannelId=@c AND Email=@e) INSERT dbo.SPChannelMembers(ChannelId,Email) VALUES(@c,@e)","@c",channel,"@e",Email)) {q.Transaction=tx;q.ExecuteNonQuery();}
     using(var q=Q(c,"UPDATE dbo.SPChannelInvitations SET Status=@s,RespondedAt=SYSUTCDATETIME() WHERE InvitationId=@i","@s",accept?"Accepted":"Declined","@i",invite)) {q.Transaction=tx;q.ExecuteNonQuery();}
     tx.Commit();return true;
    }
   }
   if(op=="members") {
    int channel=Id(Param(r,"channel"));Member(c,channel);
    return Rows(Q(c,@"SELECT m.Email AS email,u.Username AS username,u.ProfilePicture AS picture,m.MemberRole AS role
     FROM dbo.SPChannelMembers m JOIN dbo.Users u ON u.Email=m.Email WHERE m.ChannelId=@c ORDER BY CASE WHEN m.MemberRole='Owner' THEN 0 ELSE 1 END,u.Username","@c",channel));
   }
   if(op=="messages") {
    int channel=Id(Param(r,"channel"));Member(c,channel);
    return Rows(Q(c,@"SELECT TOP 200 m.MessageId AS id,m.CategoryId AS categoryId,m.AuthorEmail AS authorEmail,
     u.Username AS username,u.ProfilePicture AS picture,u.ProfileBanner AS banner,u.Major AS major,u.AcademicYear AS academicYear,
     u.Bio AS bio,u.Status AS status,u.CreatedAt AS memberSince,m.Body AS body,m.ReplyToMessageId AS replyToId,
     reply.Body AS replyText,reply.AttachmentName AS replyAttachmentName,ru.Username AS replyUsername,m.AttachmentName AS attachmentName,m.AttachmentPath AS attachmentPath,m.AttachmentMime AS attachmentMime,
     m.CreatedAt AS createdAt,m.EditedAt AS editedAt
     FROM dbo.SPChannelMessages m JOIN dbo.Users u ON u.Email=m.AuthorEmail
     LEFT JOIN dbo.SPChannelMessages reply ON reply.MessageId=m.ReplyToMessageId
     LEFT JOIN dbo.Users ru ON ru.Email=reply.AuthorEmail
     WHERE m.ChannelId=@c ORDER BY m.MessageId DESC","@c",channel));
   }
   if(op=="send") {
    int channel=Id(Param(r,"channel"));Member(c,channel);
    string body=Trim(Param(r,"body"),1000);int cat=0,reply=0;
    int.TryParse(Param(r,"category"),out cat);int.TryParse(Param(r,"reply"),out reply);
    if(cat>0 && Count(c,"SELECT COUNT(*) FROM dbo.SPChannelCategories WHERE CategoryId=@k AND ChannelId=@c","@k",cat,"@c",channel)==0)throw new Exception("Invalid category.");
    if(reply>0 && Count(c,"SELECT COUNT(*) FROM dbo.SPChannelMessages WHERE MessageId=@m AND ChannelId=@c","@m",reply,"@c",channel)==0)throw new Exception("Invalid reply.");
    var file=r.Files.Count>0?r.Files[0]:null;
    if(body.Length==0&&file==null)throw new Exception("Write a message or attach a file.");
    string filename=null,path=null,mime=null;
    if(file!=null && file.ContentLength>0) {
     if(file.ContentLength>10*1024*1024)throw new Exception("Maximum file size is 10 MB.");
     filename=Path.GetFileName(file.FileName);if(filename.Length>255)throw new Exception("Filename is too long.");
     string ext=Path.GetExtension(filename).ToLowerInvariant();
     string[] allowed={".png",".jpg",".jpeg",".gif",".webp",".pdf",".txt",".docx",".xlsx",".mp3",".wav",".mp4",".webm"};
     if(!allowed.Contains(ext))throw new Exception("Unsupported file type.");
     mime=MimeMapping.GetMimeMapping(filename);
     string folder=ctx.Server.MapPath("~/ChannelUploads/");Directory.CreateDirectory(folder);
     string saved=Guid.NewGuid().ToString("N")+ext;file.SaveAs(Path.Combine(folder,saved));path="ChannelUploads/"+saved;
    }
    try { Exec(c,@"INSERT dbo.SPChannelMessages(ChannelId,CategoryId,AuthorEmail,Body,ReplyToMessageId,AttachmentName,AttachmentPath,AttachmentMime)
      VALUES(@c,@k,@e,@b,@r,@n,@p,@mime)","@c",channel,"@k",cat>0?(object)cat:null,"@e",Email,"@b",body,"@r",reply>0?(object)reply:null,"@n",filename,"@p",path,"@mime",mime); }
    catch { if(path!=null) {string full=ctx.Server.MapPath("~/"+path);if(File.Exists(full))File.Delete(full);} throw; }
    return true;
   }
   if(op=="editMessage"||op=="deleteMessage") {
    int id=Id(Param(r,"message"));
    if(Count(c,"SELECT COUNT(*) FROM dbo.SPChannelMessages WHERE MessageId=@m AND AuthorEmail=@e AND EXISTS(SELECT 1 FROM dbo.SPChannelMembers cm WHERE cm.ChannelId=SPChannelMessages.ChannelId AND cm.Email=@e)","@m",id,"@e",Email)==0)throw new Exception("You can only change your own messages.");
    if(op=="editMessage") Exec(c,"UPDATE dbo.SPChannelMessages SET Body=@b,EditedAt=SYSUTCDATETIME() WHERE MessageId=@m","@b",Trim(Param(r,"body"),1000),"@m",id);
    else { Exec(c,"UPDATE dbo.SPChannelMessages SET ReplyToMessageId=NULL WHERE ReplyToMessageId=@m","@m",id);Exec(c,"DELETE dbo.SPChannelMessages WHERE MessageId=@m","@m",id); }
    return true;
   }
   if(op=="leaveChannel" || op=="removeMember") {
    int channel=Id(Param(r,"channel")); Member(c,channel);
    string target=Email;
    if(op=="removeMember") { Owner(c,channel); target=Trim(Param(r,"email"),256); }
    if(Count(c,"SELECT COUNT(*) FROM dbo.SPChannels WHERE ChannelId=@c AND OwnerEmail=@e","@c",channel,"@e",target)>0) throw new Exception("The owner cannot be removed or leave.");
    using(var tx=c.BeginTransaction()) {
     using(var q=Q(c,"DELETE FROM dbo.SPChannelMembers WHERE ChannelId=@c AND Email=@e","@c",channel,"@e",target)) {q.Transaction=tx;q.ExecuteNonQuery();}
     using(var q=Q(c,"DELETE FROM dbo.SPChannelInvitations WHERE ChannelId=@c AND InvitedEmail=@e","@c",channel,"@e",target)) {q.Transaction=tx;q.ExecuteNonQuery();}
     tx.Commit();
    }
    return true;
   }
   if(op=="announcements") return Rows(Q(c,@"SELECT a.AnnouncementId AS id,a.Title AS title,a.Body AS body,COALESCE(u.Username,'Former student') AS username,a.CreatedAt AS createdAt,a.EditedAt AS editedAt,CASE WHEN a.AuthorEmail=@e THEN 1 ELSE 0 END AS own FROM dbo.SPAnnouncements a LEFT JOIN dbo.Users u ON u.Email=a.AuthorEmail WHERE NOT EXISTS(SELECT 1 FROM dbo.SPAnnouncementDismissals d WHERE d.AnnouncementId=a.AnnouncementId AND d.Email=@e) ORDER BY a.AnnouncementId DESC","@e",Email));
   if(op=="createAnnouncement" || op=="editAnnouncement") {
    string title=Trim(Param(r,"title"),150), body=Trim(Param(r,"body"),2000);
    if(title.Length==0 || body.Length==0) throw new Exception("Enter a title and details.");
    if(op=="createAnnouncement") Exec(c,"INSERT dbo.SPAnnouncements(AuthorEmail,Title,Body) VALUES(@e,@t,@b)","@e",Email,"@t",title,"@b",body);
    else Exec(c,"UPDATE dbo.SPAnnouncements SET Title=@t,Body=@b,EditedAt=SYSUTCDATETIME() WHERE AnnouncementId=@a AND AuthorEmail=@e","@a",Id(Param(r,"id")),"@e",Email,"@t",title,"@b",body);
    return true;
   }
   if(op=="deleteAnnouncement") { Exec(c,"DELETE dbo.SPAnnouncements WHERE AnnouncementId=@a AND AuthorEmail=@e","@a",Id(Param(r,"id")),"@e",Email); return true; }
   if(op=="dismissAnnouncement") {
    Exec(c,@"INSERT dbo.SPAnnouncementDismissals(AnnouncementId,Email) SELECT AnnouncementId,@e FROM dbo.SPAnnouncements WHERE AnnouncementId=@a AND AuthorEmail<>@e AND NOT EXISTS(SELECT 1 FROM dbo.SPAnnouncementDismissals WITH(UPDLOCK,HOLDLOCK) WHERE AnnouncementId=@a AND Email=@e)","@a",Id(Param(r,"id")),"@e",Email); return true;
   }
   if(op=="reportMessage") {
    int id=Id(Param(r,"message")); string reason=Trim(Param(r,"reason"),60), details=Trim(Param(r,"details"),1000);
    if(!new[]{"Harassment","Hate speech","Spam","Inappropriate content","Threats","Other"}.Contains(reason)) throw new Exception("Select a valid reason.");
    using(var q=Q(c,@"INSERT dbo.SPMessageReports(MessageId,ChannelId,ChannelName,ReporterEmail,AuthorEmail,MessageBody,AttachmentName,Reason,Details) SELECT m.MessageId,m.ChannelId,ch.Name,@e,m.AuthorEmail,m.Body,m.AttachmentName,@r,@d FROM dbo.SPChannelMessages m JOIN dbo.SPChannels ch ON ch.ChannelId=m.ChannelId JOIN dbo.SPChannelMembers cm ON cm.ChannelId=m.ChannelId AND cm.Email=@e WHERE m.MessageId=@m AND m.AuthorEmail<>@e AND NOT EXISTS(SELECT 1 FROM dbo.SPMessageReports WITH(UPDLOCK,HOLDLOCK) WHERE MessageId=@m AND ReporterEmail=@e)","@m",id,"@e",Email,"@r",reason,"@d",details)) { if(q.ExecuteNonQuery()==0) throw new Exception("Message unavailable or already reported."); }
    return true;
   }
   if(op=="withdrawReport") {
    using(var q=Q(c,"UPDATE dbo.SPMessageReports SET WithdrawnAt=SYSUTCDATETIME() WHERE ReportId=@i AND ReporterEmail=@e AND Status='Pending' AND WithdrawnAt IS NULL","@i",Id(Param(r,"id")),"@e",Email)) {
     if(q.ExecuteNonQuery()==0) throw new Exception("Only your pending reports can be withdrawn.");
    }
    return true;
   }
   if(op=="safetyReports" || op=="reviewReport") {
    bool admin=Count(c,"SELECT COUNT(*) FROM dbo.Users WHERE Email=@e AND Role IN ('Admin','Administrator')","@e",Email)>0;
    if(op=="reviewReport") {
     if(!admin) throw new Exception("Administrator access required.");
     string status=Param(r,"status"), note=Trim(Param(r,"note"),1000);
     if(status!="Resolved" && status!="Dismissed") throw new Exception("Invalid status.");
     if(note.Length==0) throw new Exception("Enter a moderator response.");
     using(var q=Q(c,"UPDATE dbo.SPMessageReports SET Status=@s,ReviewedAt=SYSUTCDATETIME(),ReviewedBy=@e,ModeratorNote=@n WHERE ReportId=@i AND Status='Pending' AND WithdrawnAt IS NULL","@s",status,"@e",Email,"@n",note,"@i",Id(Param(r,"id")))) {
      if(q.ExecuteNonQuery()==0) throw new Exception("This report is no longer pending.");
     }
     return true;
    }
    var reports=Rows(Q(c,@"SELECT r.ReportId AS id,r.ChannelName AS channelName,r.Reason AS reason,r.Details AS details,
     CASE WHEN r.WithdrawnAt IS NOT NULL THEN 'Withdrawn' ELSE r.Status END AS status,
     r.CreatedAt AS createdAt,r.ReviewedAt AS reviewedAt,r.WithdrawnAt AS withdrawnAt,r.ModeratorNote AS moderatorNote,
     r.MessageBody AS body,r.AttachmentName AS attachment,COALESCE(a.Username,'Unavailable user') AS author,
     CASE WHEN @admin=1 THEN COALESCE(u.Username,'Unavailable user') ELSE NULL END AS reporter,
     CASE WHEN r.ReporterEmail=@e THEN 1 ELSE 0 END AS own
     FROM dbo.SPMessageReports r LEFT JOIN dbo.Users a ON a.Email=r.AuthorEmail LEFT JOIN dbo.Users u ON u.Email=r.ReporterEmail
     WHERE @admin=1 OR r.ReporterEmail=@e ORDER BY CASE WHEN r.Status='Pending' AND r.WithdrawnAt IS NULL THEN 0 ELSE 1 END,r.ReportId DESC","@admin",admin?1:0,"@e",Email));
    return new {admin,reports};
   }
   throw new Exception("Unknown operation.");
  }
 }
}
