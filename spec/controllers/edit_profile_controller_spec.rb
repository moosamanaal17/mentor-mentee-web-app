RSpec.describe "edit_profile controller" do
  describe "GET /profile/edit" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/profile/edit", { "rack.session" => { logged_in: false } })
      end
    end

    context "when logged in" do
      it "shows edit profile page" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_get_path_with_sessions_successful("/profile/edit",
        { "rack.session" => {logged_in: true, username: mentor.username} })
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
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_post_path_with_sessions_successful("/profile/edit",
        { "rack.session" => { logged_in: true, username: mentor.username} })
        expect(last_response.body).to include("Edit Profile")
      end
    end

    context "when the profile picture is not valid" do
      it "loads page and shows errors" do

      end
    end

    context "when the profile picture is valid and" do
      it "changes user data and redirects to profile" do

      end
    end

  end
end