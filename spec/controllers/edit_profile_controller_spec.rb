RSpec.describe "edit_profile controller" do
  describe "GET /profile/edit" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/profile/edit", { "rack.session" => { logged_in: false } })
      end
    end

    context "when logged in" do
      it "shows edit profile page" do
        user = spec_new_default_user
        spec_get_path_with_sessions_successful("/profile/edit",
        { "rack.session" => { logged_in: true, username: user.username} })
        expect(last_response.body).to include("Edit Profile")
      end
    end
  end

  describe "POST /profile/edit" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_post_and_redirect_to_login("/profile/edit", { "rack.session" => { logged_in: false } })
      end
    end

    context "when logged in" do
      it "shows edit profile page" do
        user = spec_new_default_user
        spec_post_path_with_sessions_successful("/profile/edit",
        { "rack.session" => { logged_in: true, username: user.username} })
        expect(last_response.body).to include("Edit Profile")
      end
    end

    ## test for profile pictures
    #
    #
    #
    #
    #
  end
end