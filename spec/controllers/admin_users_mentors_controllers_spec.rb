RSpec.describe "admin users mentor controller" do
  describe "GET /admin/users/mentors" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/users/mentors", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/users/mentors", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/users/mentors", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Admin with no mentors in the database" do
      it "shows mentors not found message" do
        spec_get_path_with_sessions_successful("/admin/users/mentors", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("All Mentors")
        expect(last_response.body).to include("No mentors found")
      end
    end

    context "when logged in as Admin with mentors in the database" do
      it "only shows data of users that are mentors and are verified" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2.verified = false
        mentor2.save_changes
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        spec_get_path_with_sessions_successful("/admin/users/mentors", { "rack.session" => { logged_in: true, role: "Admin" } })

        expect(last_response.body).to include(mentor1.username)
        expect(last_response.body).to include(mentor1.email)
        expect(last_response.body).to include(mentor1.year_of_study)
        expect(last_response.body).to include(mentor1.mentee_capacity.to_s)
        expect(last_response.body).not_to include("<td>#{mentor2.username}</td>")
        expect(last_response.body).not_to include("<td>#{mentee.username}</td>")
      end
    end

    context "when logged in as Admin with no mentors eligible for an experienced badge" do
      it "shows assign badge message and eligible mentors not found message" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("4th year", "Mentor")
        mentor2.experienced_badge = true
        mentor2.save_changes
        spec_get_path_with_sessions_successful("/admin/users/mentors", { "rack.session" => { logged_in: true, role: "Admin" } })

        expect(last_response.body).to include("Assign badge for experienced mentors")
        expect(last_response.body).to include("No eligible mentors found.")
      end
    end

    context "when logged in as Admin with mentors eligible for an experienced badge" do
      it "shows assign badge message and does not show eligible mentors not found message" do
        mentor1 = spec_new_default_user_with_year_and_role("4th year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("4th year", "Mentor")
        spec_get_path_with_sessions_successful("/admin/users/mentors", { "rack.session" => { logged_in: true, role: "Admin" } })

        expect(last_response.body).to include("Assign badge for experienced mentors")
        expect(last_response.body).not_to include("No eligible mentors found.")
      end
    end
  end

  describe "POST admin/users/mentors/:username/badge" do
    context "when not logged in" do
      it "redirects to login page" do
        username = "mentor"
        spec_post_and_redirect_to_login("admin/users/mentors/#{username}/badge", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        username = "mentor"
        spec_post_and_redirect_to_login("admin/users/mentors/#{username}/badge", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page" do
        username = "mentor"
        spec_post_and_redirect_to_login("admin/users/mentors/#{username}/badge", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Admin and param username on path is invalid for badge selection" do
      it "loads page and shows error" do
        username = "mentor"
        spec_post_path_with_sessions_successful("admin/users/mentors/#{username}/badge", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("All Mentors")
        expect(last_response.body).to include("Invalid mentor selection.")
      end

      it "loads page and shows error" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        spec_post_path_with_sessions_successful("admin/users/mentors/#{mentee.username}/badge", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("All Mentors")
        expect(last_response.body).to include("Invalid mentor selection.")
      end

      it "loads page and shows error" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_post_path_with_sessions_successful("admin/users/mentors/#{mentor.username}/badge", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("All Mentors")
        expect(last_response.body).to include("Invalid mentor selection.")
      end
    end

    context "when logged in as Admin and param username on path is valid for badge selection" do
      it "redirects to get path version and changes mentor's badge to true" do
        mentor = spec_new_default_user_with_year_and_role("4th year", "Mentor")
        post "admin/users/mentors/#{mentor.username}/badge", {}, { "rack.session" => { logged_in: true, role: "Admin" } }
        mentor = User.where(username: mentor.username).first

        expect(mentor.experienced_badge).to be true
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/users/mentors")
      end
    end
  end
end