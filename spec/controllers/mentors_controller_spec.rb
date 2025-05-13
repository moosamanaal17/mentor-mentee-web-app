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

    context "when mente has already been matched" do
      it "redirects to mentee dashboard and sets session block block_browsing" do
        match = Match.create(mentor_username: "mentor", mentee_username: "mentee", created_at: Time.now)
        get "/mentors", {}, { "rack.session" => { logged_in: true, role: "Mentee", username: match.mentee_username } }

        expect(last_request.session[:block_browsing]).to eq("You are already matched with a mentor. You cannot apply to more mentors.")
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/mentee/dashboard")
      end
    end

    context "when logged in as Mentee with no available mentors" do
      it "shows a no available mentors message" do
        spec_get_path_with_sessions_successful("/mentors", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Available Mentors")
        expect(last_response.body).to include("No mentors currently available.")
      end
    end

    context "when no verified mentors are available" do
      it "shows a no available mentors message" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.verified = false
        mentor.save_changes
    
        spec_get_path_with_sessions_successful("/mentors", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Available Mentors")
        expect(last_response.body).to include("No mentors currently available.")
      end
    end

    context "when logged in as Mentee with available mentors" do
      it "shows available mentors" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_get_path_with_sessions_successful("/mentors", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Available Mentors")
        expect(last_response.body).to include(mentor.year_of_study)
      end

      it "shows correct number of mentors with respective data" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor3 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_get_path_with_sessions_successful("/mentors", { "rack.session" => { logged_in: true, role: "Mentee" } })
        expect(last_response.body).to include("Available Mentors")
        expect(last_response.body).to include("M3")
      end
    end

    context "when the mentee has created an application" do
      it "shows an application message" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        spec_get_path_with_sessions_successful("/mentors",
          { "rack.session" => { logged_in: true, role: "Mentee", username: mentee.username } })
        expect(last_response.body).to include("Available Mentors")
        expect(last_response.body).to include("You have already applied to this mentor.")
      end
    end
  end

  describe "POST /mentors/apply/:mentor_username" do
    context "when session role is different than Mentee" do
      it "redirects to login page" do
        mentor_name = "not_user"
        spec_post_and_redirect_to_login("/mentors/apply/#{mentor_name}", { "rack.session" => { role: "Admin" } })
      end

      it "redirects to login page" do
        mentor_name = "not_user"
        spec_post_and_redirect_to_login("/mentors/apply/#{mentor_name}", { "rack.session" => { role: "Mentor" } })
      end
    end

    context "when session role is Mentee but mentor does not exist in the database" do
      it "loads the mentors page and does not create any application" do
        mentor_name = "not_user"
        post "/mentors/apply/#{mentor_name}", {},
        { "rack.session" => { logged_in: true, role: "Mentee", username: "mentee_name" } }
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Available Mentors")
      end
    end

    context "when mentor is in the database but params are not valid" do
      it "loads the mentors page, shows errors and does not create any application" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.mentee_count = 3
        mentor.save_changes
        post "/mentors/apply/#{mentor.username}", {"justification" => ""},
          { "rack.session" => { logged_in: true, role: "Mentee", username: "mentee_name" } }
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("There was a problem with your application:")
        expect(last_response.body).to include("justification is required")
        expect(last_response.body).to include("This mentor is no longer available.")
      end

      it "shows applied and verified mentors data" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor1, mentee)
        post "/mentors/apply/#{mentor2.username}", {"justification" => ""},
          { "rack.session" => { logged_in: true, role: "Mentee", username: mentee.username } }
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("M2")
        expect(last_response.body).to include(mentor2.year_of_study)
        expect(last_response.body).to include("You have already applied to this mentor.")
      end
    end

    context "when mentor is in the database and params are valid" do
      it "creates an application and it redirect to get path" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        post "/mentors/apply/#{mentor.username}", {"justification" => "justification"},
          { "rack.session" => { logged_in: true, role: "Mentee", username: mentee.username } }
        new_application = Application.where(mentor_username: mentor.username,
                                            mentee_username: mentee.username).first
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/mentee/dashboard")
        expect(new_application.mentor_username).to eq(mentor.username)
        expect(new_application.mentee_username).to eq(mentee.username)
        expect(new_application.status).to eq("pending")
      end
    end
  end

  describe "POST /mentors/report/:mentor_username" do
    context "when not logged in" do
      it "redirects to login page" do
        reported_username = "user"
        spec_post_and_redirect_to_login("/mentors/report/#{reported_username}", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        reported_username = "mentor"
        spec_post_and_redirect_to_login("/mentors/report/#{reported_username}", { "rack.session" => { role: "Admin" } })
      end

      it "redirects to login page" do
        reported_username = "mentor"
        spec_post_and_redirect_to_login("/mentors/report/#{reported_username}", { "rack.session" => { role: "Mentor" } })
      end
    end

    context "when logged in as Mentee with valid report values" do
      it "creates a new report and redirects to mentors get path" do
        reported_username = "mentor"
        post "/mentors/report/#{reported_username}", {reason: "reason"},
          { "rack.session" => { logged_in: true, role: "Mentee", username: "mentee" } }
        report = Report.where(reported_user: reported_username).first
        
        expect(report.reporter).to eq("mentee")
        expect(report.reported_user).to eq("mentor")
        expect(report.role).to eq("Mentor")
        expect(report.reason).to eq("reason")
        expect(last_response).to be_redirect
        expect(last_response.location).to include("/mentors")
      end
    end
  end
end