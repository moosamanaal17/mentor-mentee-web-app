RSpec.describe "admin reassign controller" do
  describe "GET /admin/reassign" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/reassign", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is not Admin" do
      it "redirects to login page if role is Mentor" do
        spec_get_and_redirect_to_login("/admin/reassign", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page if role is Mentee" do
        spec_get_and_redirect_to_login("/admin/reassign", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Admin with no matches" do
      it "renders the reassignments page with unmatched mentees and available mentors" do
        spec_get_path_with_sessions_successful("/admin/reassign", { "rack.session" => { logged_in: true, role: "Admin" } })
  
        expect(last_response.body).to include("All Current Mentor-Mentee Matches")
        expect(last_response.body).to include("No active matches found.")
      end
    end

    context "when logged in as Admin" do
      it "renders the reassignments page with unmatched mentees and available mentors" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        Match.create(mentee_username: mentee.username, mentor_username: mentor.username)
        match = Match.where(mentee_username: mentee.username).first
  
        spec_get_path_with_sessions_successful("/admin/reassign", { "rack.session" => { logged_in: true, role: "Admin" } })
  
        expect(last_response.body).to include(match.mentee_username)
        expect(last_response.body).to include(match.mentor_username)
      end
    end
  end

  describe "POST /admin/reassign" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_post_and_redirect_to_login("/admin/reassign", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is not Admin" do
      it "redirects to login page" do
        spec_post_and_redirect_to_login("/admin/reassign", { "rack.session" => { logged_in: true, role: "Mentor" } })
      end
    end

    context "when session is valid and mentor is available" do
      it "assigns mentor to mentee and redirects to reassign page" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")

        post "/admin/reassign",
             { mentee_username: mentee.username, mentor_username: mentor.username },
             { "rack.session" => { logged_in: true, role: "Admin", username: admin.username } }

        match = Match.where(mentor_username: mentor.username, mentee_username: mentee.username).first
        mentor = User.where(username: mentor.username).first
        
        expect(match).not_to be_nil
        expect(mentor.mentee_count).to eq(1)
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/reassign")
      end
    end

    context "when mentor or mentee does not exist" do
      it "does not create a match and redirects back" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")

        post "/admin/reassign",
             { mentee_username: "fake_mentee", mentor_username: "fake_mentor" },
             { "rack.session" => { logged_in: true, role: "Admin", username: admin.username } }

        match = Match.where(mentor_username: "fake_mentor", mentee_username: "fake_mentee").first

        expect(match).to be_nil
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/reassign")
      end
    end
  end

  describe "POST /admin/unmatch" do
    context "when not logged in" do
      it "redirects to the login page" do
        spec_post_and_redirect_to_login("/admin/unmatch", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is not Admin" do
      it "redirects to the login page" do
        spec_post_and_redirect_to_login("/admin/unmatch", { "rack.session" => { logged_in: true, role: "Mentor" } })
      end
    end

    context "when logged in as Admin and match exists" do
      it "removes the match, updates mentor's mentee count and application status" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        Match.create(mentor_username: mentor.username, mentee_username: mentee.username)
        mentor.mentee_count = 1
        mentor.save_changes
        Application.create(mentee_username: mentee.username, mentor_username: mentor.username, status: "matched")

        post "/admin/unmatch",
             { mentee_username: mentee.username },
             { "rack.session" => { logged_in: true, role: "Admin", username: admin.username } }

        mentor = User.where(username: mentor.username).first
        application = Application.where(mentee_username: mentee.username).first

        expect(Match.where(mentee_username: mentee.username).count).to eq(0)
        expect(mentor.mentee_count).to eq(0)
        expect(application.status).to eq("unmatched_by_admin")
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/reassign")
      end
    end

    context "when no match exists for the given mentee" do
      it "does nothing and redirects to reassign page" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")

        post "/admin/unmatch",
             { mentee_username: mentee.username },
             { "rack.session" => { logged_in: true, role: "Admin", username: admin.username } }

        expect(Match.where(mentee_username: mentee.username).count).to eq(0)
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/reassign")
      end
    end
  end
end