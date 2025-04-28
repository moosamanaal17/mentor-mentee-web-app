RSpec.describe "mentors controllers" do
  describe "GET /mentors" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentors", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is not Mentee" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentors", { "rack.session" => { role: "Admin" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentors", { "rack.session" => { role: "Mentor" } })
      end
    end

    context "when logged in as Mentee" do
      it "shows correct text on page" do
        spec_get_path_with_sessions_successful("/mentors", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Available Mentors")
      end
    end

    context "when logged in as Mentee with available mentors" do
      it "shows available mentors" do
        spec_get_path_with_sessions_successful("/mentors", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Available Mentors")
        expect(last_response.body).to include("No mentors currently available.")
      end
    end

    context "when logged in as Mentee with available mentors" do
      it "shows available mentors" do
        user = spec_new_default_user
        user.verified = true
        user.save_changes
        spec_get_path_with_sessions_successful("/mentors", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Available Mentors")
        expect(last_response.body).to include("2nd year")
      end
    end

    context "when logged in as Mentee with available mentors" do
      it "shows correct number of mentors" do
        user1 = add_user_to_db("user1", "a@gmail.com", "pass", "pass", "2nd year", "Mentor")
        user1.verified = true
        user1.save_changes
        user2 = add_user_to_db("user2", "a@gmail.com", "pass", "pass", "2nd year", "Mentor")
        user2.verified = true
        user2.save_changes
        user3 = add_user_to_db("user3", "a@gmail.com", "pass", "pass", "2nd year", "Mentor")
        user3.verified = true
        user3.save_changes
        spec_get_path_with_sessions_successful("/mentors", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Available Mentors")
        expect(last_response.body).to include("M3")
      end
    end

    # more tests for mentee applications
    #
    #
    #
    #
  end
end