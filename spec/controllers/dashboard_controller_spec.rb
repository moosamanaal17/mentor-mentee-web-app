RSpec.describe "dashboard controllers" do
  describe "GET /admin/dashboard" do
    context "when not logged in" do
      it "it redirects to login page" do
        get "/admin/dashboard"
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end

    context "when logged in and session role is different" do
      it "it redirects to login page" do
        get "/admin/dashboard", {}, { "rack.session" => { logged_in: true, role: "Mentor" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end

      it "it redirects to login page" do
        get "/admin/dashboard", {}, { "rack.session" => { logged_in: true, role: "Mentee" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end

    context "when logged in as Admin" do
      it "says you are now logged in" do
        get "/admin/dashboard", {}, { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response).to be_ok
        expect(last_response.body).to include("Admin Dashboard: Account Management")
      end
    end
  end

  describe "GET /mentor/dashboard" do
    context "when not logged in" do
      it "it redirects to login page" do
        get "/mentor/dashboard"
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end

    context "when logged in and session role is different" do
      it "it redirects to login page" do
        get "/mentor/dashboard", {}, { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end

      it "it redirects to login page" do
        get "/mentor/dashboard", {}, { "rack.session" => { logged_in: true, role: "Mentee" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end

    context "when logged in as Mentor" do
      it "says you are now logged in" do
        get "/mentor/dashboard", {}, { "rack.session" => { logged_in: true, role: "Mentor" } }
        expect(last_response).to be_ok
        expect(last_response.body).to include("Welcome, Mentor!")
      end
    end
  end

  describe "GET /mentee/dashboard" do
    context "when not logged in" do
      it "it redirects to login page" do
        get "/mentee/dashboard"
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end

    context "when logged in and session role is different" do
      it "it redirects to login page" do
        get "/mentee/dashboard", {}, { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end

      it "it redirects to login page" do
        get "/mentee/dashboard", {}, { "rack.session" => { logged_in: true, role: "Mentor" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end

    context "when logged in as Mentee" do
      it "says you are now logged in" do
        get "/mentee/dashboard", {}, { "rack.session" => { logged_in: true, role: "Mentee" } }
        expect(last_response).to be_ok
        expect(last_response.body).to include("Welcome, Mentee!")
      end
    end
  end
end