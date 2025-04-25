RSpec.describe "dashboard controllers" do
  describe "GET /admin/dashboard" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/dashboard", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/dashboard", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/dashboard", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Admin" do
      it "shows admin dashboard" do
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Admin Dashboard: Account Management")
      end
    end
  end

  describe "GET /mentor/dashboard" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/dashboard", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/dashboard", { "rack.session" => { role: "Admin" } })
      end
  
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/dashboard", { "rack.session" => { role: "Mentee" } })
      end
    end
  
    context "when logged in as Mentor" do
      it "shows the Mentor dashboard" do
        spec_get_path_with_sessions_successful("/mentor/dashboard", { "rack.session" => { logged_in: true, role: "Mentor" } })
        expect(last_response.body).to include("Welcome, Mentor!")
      end
    end
  end
  
  describe "GET /mentee/dashboard" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/dashboard", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/dashboard", { "rack.session" => { role: "Admin" } })
      end
  
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/dashboard", { "rack.session" => { role: "Mentor" } })
      end
    end
  
    context "when logged in as Mentee" do
      it "shows the Mentee dashboard" do
        spec_get_path_with_sessions_successful("/mentee/dashboard", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Welcome, Mentee!")
      end
    end
  end
end