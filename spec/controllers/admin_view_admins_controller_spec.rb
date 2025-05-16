RSpec.describe "admin view admins controller" do
  describe "GET /admin/view_admins" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/view_admins", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is not Admin" do
      it "redirects to login page if role is Mentor" do
        spec_get_and_redirect_to_login("/admin/view_admins", { "rack.session" => { logged_in: true, role: "Mentor" } })
      end

      it "redirects to login page if role is Mentee" do
        spec_get_and_redirect_to_login("/admin/view_admins", { "rack.session" => { logged_in: true, role: "Mentee" } })
      end
    end

    context "when logged in as Admin and no admins in database" do
      it "shows no admins found message" do
        spec_get_path_with_sessions_successful("/admin/view_admins", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("All Current Admins")
        expect(last_response.body).to include("No admin accounts found.")
      end
    end

    context "when logged in as Admin with admins in database" do
      it "shows all admins" do
        admin1 = spec_new_default_user_with_year_and_role("", "Admin")
        admin2 = spec_new_default_user_with_year_and_role("", "Admin")

        spec_get_path_with_sessions_successful("/admin/view_admins", { "rack.session" => { logged_in: true, role: "Admin" } })

        expect(last_response.body).to include(admin1.username)
        expect(last_response.body).to include(admin1.email)
        expect(last_response.body).to include(admin2.username)
        expect(last_response.body).to include(admin2.email)
      end
    end
  end
end