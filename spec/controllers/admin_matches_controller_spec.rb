RSpec.describe "admin matches controller" do
  describe "GET /admin/matches" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/matches", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/matches", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/matches", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Admin with no matches in the database" do
      it "shows mentors not active matches message" do
        spec_get_path_with_sessions_successful("/admin/matches", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("All Current Mentor-Mentee Matches")
        expect(last_response.body).to include("No active matches found.")
      end
    end

    context "when logged in as Admin with matches in the database" do
      it "shows matches data" do
        match1 = Match.create(mentor_username: "mentor1", mentee_username: "mentee1", created_at: Time.new(2025, 2, 21))
        match2 = Match.create(mentor_username: "mentor1", mentee_username: "mentee2", created_at: Time.new(2026, 1, 19))
        spec_get_path_with_sessions_successful("/admin/matches", { "rack.session" => { logged_in: true, role: "Admin" } })

        
        expect(last_response.body).to include(match1.mentor_username)
        expect(last_response.body).to include(match1.mentee_username)
        expect(last_response.body).to include(match1.created_at.strftime("%d %b %Y"))
        expect(last_response.body).to include(match2.mentor_username)
        expect(last_response.body).to include(match2.mentee_username)
        expect(last_response.body).to include(match2.created_at.strftime("%d %b %Y"))
      end
    end
  end
end