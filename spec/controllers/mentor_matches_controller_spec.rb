RSpec.describe "mentor matches controllers" do
  describe "GET /mentor/matches" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/matches", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/matches", { "rack.session" => { role: "Admin" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/matches", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Mentor and no matches assigned with that mentor" do
      it "shows page title and no mentees assigned message" do
        spec_get_path_with_sessions_successful("/mentor/matches", { "rack.session" => { logged_in: true, role: "Mentor" } })
        expect(last_response.body).to include("Your Assigned Mentees")
        expect(last_response.body).to include("No mentees assigned yet.")
      end
    end
  end
end