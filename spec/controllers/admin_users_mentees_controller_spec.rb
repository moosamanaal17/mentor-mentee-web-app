RSpec.describe "admin users mentee controller" do
  describe "GET /admin/users/mentees" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/users/mentees", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/users/mentees", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/users/mentees", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Admin with no mentees in the database" do
      it "shows mentees not found message" do
        spec_get_path_with_sessions_successful("/admin/users/mentees", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("All Mentees")
        expect(last_response.body).to include("No mentees found")
      end
    end

    context "when logged in as Admin with mentees in the database" do
      it "only shows data of users that are mentees and are verified" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee1 = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentee2 = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentee2.verified = false
        mentee2.save_changes
        spec_get_path_with_sessions_successful("/admin/users/mentees", { "rack.session" => { logged_in: true, role: "Admin" } })

        expect(last_response.body).to include(mentee1.username)
        expect(last_response.body).to include(mentee1.email)
        expect(last_response.body).to include(mentee1.year_of_study)
        expect(last_response.body).not_to include(mentee2.username)
        expect(last_response.body).not_to include(mentor.username)
      end
    end
  end
end