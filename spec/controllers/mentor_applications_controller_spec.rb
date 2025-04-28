RSpec.describe "mentor applications controllers" do
  describe "GET /mentor/applications" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/applications", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is not Mentor" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/applications", { "rack.session" => { role: "Admin" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/applications", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Mentor" do
      it "shows correct text on page" do
        spec_get_path_with_sessions_successful("/mentor/applications", { "rack.session" => { logged_in: true, role: "Mentor" } })
        expect(last_response.body).to include("Mentee Applications")
      end
    end
  end
end