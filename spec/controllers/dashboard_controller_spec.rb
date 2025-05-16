RSpec.describe "dashboard controllers" do
  describe "GET /admin/dashboard" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/dashboard", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/dashboard", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/dashboard", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Admin" do
      it "shows admin dashboard" do
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Admin Dashboard: Account Management")
      end
    end

    context "when logged in as Admin with no users to verify" do
      it "shows no pending users message" do
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("No pending mentor/mentee accounts to verify.")
      end
    end

    context "when logged in as Admin with users to verify" do
      it "shows pending users message" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.verified = false
        mentor.save_changes
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Pending Users")
      end

      it "shows unverified user data" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.verified = false
        mentor.save_changes
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Pending Users")
        expect(last_response.body).to include(mentor.username)
        expect(last_response.body).to include(mentor.email)
      end

      it "shows multiple unverified users data" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor1.verified = false
        mentor1.save_changes
        mentor2 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2.verified = false
        mentor2.save_changes
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentee.verified = false
        mentee.save_changes
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Pending Users")
        expect(last_response.body).to include(mentor1.username)
        expect(last_response.body).to include(mentor2.email)
        expect(last_response.body).to include(mentee.role)
      end
    end
  end

  describe "POST /admin/verify/:username" do
    context "when session role is different than Admin" do
      it "redirects to login page" do
        username = "mentor"
        spec_post_and_redirect_to_login("/admin/verify/#{username}", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page" do
        username = "mentee"
        spec_post_and_redirect_to_login("/admin/verify/#{username}", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when session role is Admin and user does not exist in the database" do
      it "does not verifies the user and redirects to admin dashboard" do
        username = "not_user"
        post "/admin/verify/#{username}", {}, { "rack.session" => { role: "Admin" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end
    end

    context "when the user is already verified" do
      it "remains verified and redirects to admin dashboard" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentee.verified = false
        mentee.save_changes
        post "/admin/verify/#{mentee.username}", {}, { "rack.session" => { role: "Admin" } }
        mentee = User.where(username: mentee.username).first

        expect(mentee.verified).to be true
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end
    end

    context "when user with username param is found in database" do
      it "verifies the user and redirects to admin dashboard" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.verified = false
        mentor.save_changes
        post "/admin/verify/#{mentor.username}", {}, { "rack.session" => { role: "Admin" } }
        mentor = User.where(username: mentor.username).first

        expect(mentor.verified).to be true
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end
    end
  end

  describe "POST /admin/set_default_capacity" do
    context "when capacity param is invalid" do
      it "redirects to dashborad get path but settings values remains the same" do
        Setting.set("default_mentee_capacity", 4)
        post "/admin/set_default_capacity", "default_capacity" => "hola"
        expect(Setting.get("default_mentee_capacity").to_i).to eq(4)
        expect(last_response).to be_redirect
        expect(last_response.location).to include("/admin/dashboard")
      end

      it "redirects to dashborad get path but settings values remains the same" do
        Setting.set("default_mentee_capacity", 4)
        post "/admin/set_default_capacity", "default_capacity" => -6
        expect(Setting.get("default_mentee_capacity").to_i).to eq(4)
        expect(last_response).to be_redirect
        expect(last_response.location).to include("/admin/dashboard")
      end
    end

    context "when capacity param is valid" do
      it "redirects to dashborad get path and updtaes settings" do
        Setting.set("default_mentee_capacity", 4)
        post "/admin/set_default_capacity", "default_capacity" => 3
        expect(Setting.get("default_mentee_capacity").to_i).to eq(3)
        expect(last_response).to be_redirect
        expect(last_response.location).to include("/admin/dashboard")
      end
    end
  end

  describe "POST /admin/unflag/:username" do
    context "when not logged in" do
      it "redirects to login page" do
        username = "testuser"
        post "/admin/unflag/#{username}", {}, { "rack.session" => { logged_in: false } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end
  
    context "when session role is not Admin" do
      it "redirects to login page" do
        username = "testuser"
        post "/admin/unflag/#{username}", {}, { "rack.session" => { logged_in: true, role: "Mentee" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end
  
    context "when session is valid and the user is flagged" do
      it "unflags the user successfully" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        user = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        FlaggedUser.flag(username: user.username, reason: "Inappropriate content", flagged_by: admin.username)
  
        post "/admin/unflag/#{user.username}", {}, { "rack.session" => { logged_in: true, role: "Admin", username: admin.username } }
        
        flagged_user = FlaggedUser.where(username: user.username).first
        expect(flagged_user.status).to eq("resolved")
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end
    end
  end

  describe "POST /admin/delete_user/:username" do
    context "when not logged in" do
      it "redirects to the login page" do
        username = "testuser"
        post "/admin/delete_user/#{username}", {}, { "rack.session" => { logged_in: false } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end
  
    context "when session role is not Admin" do
      it "redirects to the login page" do
        username = "testuser"
        post "/admin/delete_user/#{username}", {}, { "rack.session" => { logged_in: true, role: "Mentee" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end
  
    context "when session is valid and the user exists" do
      it "deletes the user data as well as applications and reports" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        report = Report.create(reporter: admin.username, reported_user: mentee.username, reason: "Spam", created_at: Time.now)
  
        post "/admin/delete_user/#{mentee.username}", {}, { "rack.session" => { logged_in: true, role: "Admin", username: admin.username } }

        expect(Application.where(mentee_username: mentee.username).count).to eq(0)
        expect(Report.where(reported_user: mentee.username).count).to eq(0)

        mentee = User.where(username: mentee.username).first
        expect(mentee).to be_nil
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end

      it "archives and deletes the user and associated data, including matches" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        match = Match.create(mentee_username: mentee.username, mentor_username: mentor.username)
  
        post "/admin/delete_user/#{mentee.username}", {}, { "rack.session" => { logged_in: true, role: "Admin", username: admin.username } }
  
        expect(Match.where(mentee_username: mentee.username).count).to eq(0)
        mentee = User.where(username: mentee.username).first
        expect(mentee).to be_nil
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end
    end
  end

  describe "GET /mentor/dashboard" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/dashboard", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/dashboard", { "rack.session" => { role: "Admin" } })
      end
  
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/dashboard", { "rack.session" => { role: "Mentee" } })
      end
    end
  
    context "when logged in as Mentor" do
      it "shows the Mentor dashboard" do
        spec_get_path_with_sessions_successful("/mentor/dashboard", { "rack.session" => { logged_in: true, role: "Mentor" } })
        expect(last_response.body).to include("Welcome, Mentor!")
      end
    end
  end
  
  describe "GET /mentee/dashboard" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/dashboard", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/dashboard", { "rack.session" => { role: "Admin" } })
      end
  
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/dashboard", { "rack.session" => { role: "Mentor" } })
      end
    end
  
    context "when logged in as Mentee" do
      it "shows the Mentee dashboard" do
        spec_get_path_with_sessions_successful("/mentee/dashboard", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Welcome, Mentee!")
      end
    end

    context "when mentee has not created any application yet" do
      it "shows a no applications message" do
        spec_get_path_with_sessions_successful("/mentee/dashboard", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Welcome, Mentee!")
        expect(last_response.body).to include("You haven't applied to any mentors yet.")
      end
    end

    context "when mentee has created applications" do
      it "shows applications data" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application1 = spec_new_default_application_with_mentor_and_mentee(mentor1, mentee)
        application2 = spec_new_default_application_with_mentor_and_mentee(mentor2, mentee)
        spec_get_path_with_sessions_successful("/mentee/dashboard",
          { "rack.session" => { logged_in: true, role: "Mentee", username: mentee.username } })
        expect(last_response.body).to include(mentor1.username)
        expect(last_response.body).to include(mentor2.username)
        expect(last_response.body).to include(application1.status.capitalize)
        expect(last_response.body).to include(application2.justification)
      end
    end

    # one test for different applications status

    context "when mentee's pending applications are invalid due to a mentor being unavailable" do
      it "shows unavailable mentors names notifications" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application1 = spec_new_default_application_with_mentor_and_mentee(mentor1, mentee)
        application2 = spec_new_default_application_with_mentor_and_mentee(mentor2, mentee)
        mentor1.mentee_count = 3
        mentor1.save_changes
        mentor2.mentee_count = 3
        mentor2.save_changes
        spec_get_path_with_sessions_successful("/mentee/dashboard",
          { "rack.session" => { logged_in: true, role: "Mentee", username: mentee.username } })
        expect(last_response.body).to include("Your selected mentor #{mentor1.username} is no longer available.")
        expect(last_response.body).to include("Your selected mentor #{mentor2.username} is no longer available.")
      end
    end
  end
end