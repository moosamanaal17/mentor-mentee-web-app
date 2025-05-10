RSpec.describe "mentee match controllers" do
  describe "GET /mentee/match" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/match", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/match", { "rack.session" => { role: "Admin" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/match", { "rack.session" => { role: "Mentor" } })
      end
    end

    context "when logged in as Mentee and not matched yet" do
      it "shows page title and no mentor assigned message" do
        spec_get_path_with_sessions_successful("/mentee/match", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Your assigned mentors")
        expect(last_response.body).to include("You have not been matched with a mentor yet.")
      end
    end

    context "when logged in as Mentee and match exists but mentord is not on database" do
      it "loads page and does not show menotr" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        Match.create(mentor_username: "not_mentor", mentee_username: mentee.username)
        spec_get_path_with_sessions_successful("/mentee/match",
          { "rack.session" => { logged_in: true, role: "Mentee", username: mentee.username } })
    
        expect(last_response.body).to include("Your assigned mentors")
        expect(last_response.body).not_to include("not_mentor")
      end
    end

    context "when logged in as Mentee and a match exists" do
      it "shows mentor's data" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        Match.create(mentor_username: mentor.username, mentee_username: mentee.username)
        spec_get_path_with_sessions_successful("/mentee/match",
          { "rack.session" => { logged_in: true, role: "Mentee", username: mentee.username } })
    
        expect(last_response.body).to include(mentor.username)
        expect(last_response.body).to include(mentor.email)
      end
    end
  end
end