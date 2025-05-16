RSpec.describe "admin archived users controller" do
  describe "GET /admin/archived_users" do
    context "when not logged in" do
      it "redirects to the login page" do
        spec_get_and_redirect_to_login("/admin/archived_users", { "rack.session" => { logged_in: false } })
      end
    end

    context "when logged in as non-admin" do
      it "redirects if role is Mentor" do
        spec_get_and_redirect_to_login("/admin/archived_users", { "rack.session" => { logged_in: true, role: "Mentor" } })
      end

      it "redirects if role is Mentee" do
        spec_get_and_redirect_to_login("/admin/archived_users", { "rack.session" => { logged_in: true, role: "Mentee" } })
      end
    end

    context "when logged in as Admin with no archived users" do
      it "shows appropriate message" do
        ArchivedUser.dataset.delete
        spec_get_path_with_sessions_successful("/admin/archived_users", { "rack.session" => { logged_in: true, role: "Admin" } })

        expect(last_response.body).to include("Archived Users")
        expect(last_response.body).to include("No archived users found.")
      end
    end

    context "when logged in as Admin with archived users" do
      it "displays archived users sorted by deleted_at descending" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentee.archive!(deleted_by: "admin", reason: "Violation A")

        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.archive!(deleted_by: "admin", reason: "Violation B")

        spec_get_path_with_sessions_successful("/admin/archived_users", { "rack.session" => { logged_in: true, role: "Admin" } })
        mentee = ArchivedUser.where(username: mentee.username).first
        mentor = ArchivedUser.where(username: mentor.username).first

        expect(last_response.body).to include(mentee.username)
        expect(last_response.body).to include(mentee.email)
        expect(last_response.body).to include(mentee.reason)
        expect(last_response.body).to include(mentor.username)
        expect(last_response.body).to include(mentor.reason)
      end
    end
  end
end