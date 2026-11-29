using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;

namespace SeniorProject
{
    public partial class Channels : Page
    {
        public string ChatFirstName { get; private set; } = "";
        public string ChatUsername { get; private set; } = "";
        public string ChatAvatarUrl { get; private set; } = "";
        public string ChatBannerUrl { get; private set; } = "";
        public string ChatMajor { get; private set; } = "";
        public string ChatYear { get; private set; } = "";
        public string ChatBio { get; private set; } = "";
        public string ChatStatus { get; private set; } = "";
        public string ChatMemberSince { get; private set; } = "";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserEmail"] == null) { Response.Redirect("LogInPage.aspx"); return; }
            ChatAvatarUrl = ResolveUrl("~/Images/default-avatar.png");
            using (var c = new SqlConnection(ConfigurationManager.ConnectionStrings["SeniorProjectConnection"].ConnectionString))
            using (var cmd = new SqlCommand(@"SELECT FirstName, Username, ProfilePicture, ProfileBanner, Major, AcademicYear, Bio, Status, CreatedAt
                FROM dbo.Users WHERE Email=@email", c))
            {
                cmd.Parameters.AddWithValue("@email", Session["UserEmail"].ToString());
                c.Open();
                using (var r = cmd.ExecuteReader())
                {
                    if (!r.Read()) { Response.Redirect("LogInPage.aspx"); return; }
                    ChatUsername = V(r, "Username");
                    ChatFirstName = V(r, "FirstName");
                    var pic = V(r, "ProfilePicture");
                    if (pic.Length > 0) ChatAvatarUrl = ResolveUrl("~/Images/" + System.IO.Path.GetFileName(pic));
                    var banner = V(r, "ProfileBanner");
                    if (banner.Length > 0) ChatBannerUrl = ResolveUrl("~/Images/" + System.IO.Path.GetFileName(banner));
                    ChatMajor = V(r, "Major"); ChatYear = V(r, "AcademicYear");
                    ChatBio = V(r, "Bio"); ChatStatus = V(r, "Status");
                    if (r["CreatedAt"] != DBNull.Value) ChatMemberSince = ((DateTime)r["CreatedAt"]).ToString("MMMM d, yyyy");
                }
            }
        }
        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            System.Web.Security.FormsAuthentication.SignOut();
            Response.Redirect("LogInPage.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private static string V(SqlDataReader r, string column) { return r[column] == DBNull.Value ? "" : Convert.ToString(r[column]); }
    }
}
