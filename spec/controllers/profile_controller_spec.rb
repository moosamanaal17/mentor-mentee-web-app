RSpec.describe "profile controller" do
  describe "GET /profile" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/profile", { "rack.session" => { logged_in: false } })
      end
    end

    context "when logged in" do
      it "shows profile page and users data" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.background = "I'm doing a Computer Science minor"
        mentor.goals = "Pass"
        mentor.save_changes
        spec_get_path_with_sessions_successful("/profile",
        { "rack.session" => { logged_in: true, username: mentor.username} })
        expect(last_response.body).to include("Your Profile")
        expect(last_response.body).to include(mentor.username)
        expect(last_response.body).to include(mentor.email)
        expect(last_response.body).to include(mentor.role)
        expect(last_response.body).to include(mentor.year_of_study)
        expect(last_response.body).to include(mentor.background)
        expect(last_response.body).to include(mentor.goals)
      end
    end
  end
end