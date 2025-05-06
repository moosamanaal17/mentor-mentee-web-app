RSpec.describe "index controller" do
  describe "GET /" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/", { "rack.session" => { logged_in: false } })
      end
    end

    context "when logged in with a valid role" do
      it "redirects to admin dashboard" do
        get "/", {}, { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end

      it "redirects to mentor dashboard" do
        get "/", {}, { "rack.session" => { logged_in: true, role: "Mentor" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/mentor/dashboard")
      end

      it "redirects to mentee dashboard" do
        get "/", {}, { "rack.session" => { logged_in: true, role: "Mentee" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/mentee/dashboard")
      end
    end

    context "when logged in without a role" do
      it "redirects to logout page" do
        get "/", {}, { "rack.session" => { logged_in: true } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/logout")
      end
    end

    context "when logged in with and invalid role" do
      it "redirects to logout page" do
        get "/", {}, { "rack.session" => { logged_in: true, role: "not_role" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/logout")
      end
    end
  end
end