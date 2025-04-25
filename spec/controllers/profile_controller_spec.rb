RSpec.describe "dashboard controllers" do
  describe "GET /profile" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/profile", { "rack.session" => { logged_in: false } })
      end
    end

    context "when logged in" do
      it "shows profile page" do
        user = spec_new_default_user
        spec_get_path_with_sessions_successful("/profile",
        { "rack.session" => { logged_in: true, username: user.username} })
        expect(last_response.body).to include(user.username)
      end
    end
  end
end