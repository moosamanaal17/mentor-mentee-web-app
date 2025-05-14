RSpec.describe "mentor applications controllers" do
  describe "GET /mentor/applications" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/applications", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is not Mentor" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/applications", { "rack.session" => { role: "Admin" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/applications", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Mentor" do
      it "shows admin dashboard" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_get_path_with_sessions_successful("/mentor/applications",
        { "rack.session" => { logged_in: true, role: mentor.role, username: mentor.username } })
        expect(last_response.body).to include("Mentee Applications")
      end
    end

    context "when no applications with mentor's username is found" do
      it "shows no applications message" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_get_path_with_sessions_successful("/mentor/applications",
        { "rack.session" => { logged_in: true, role: mentor.role, username: mentor.username } })
        expect(last_response.body).to include("Mentee Applications")
        expect(last_response.body).to include("No applications at the moment.")
      end
    end

    context "when mentor has non-pending applications" do
      it "does not show those applications" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        application.status = "accepted"
        application.save_changes
        spec_get_path_with_sessions_successful("/mentor/applications",
        { "rack.session" => { logged_in: true, role: mentor.role, username: mentor.username } })
        expect(last_response.body).to include("Mentee Applications")
        expect(last_response.body).to include("No applications at the moment.")
      end
    end

    context "when mentor has applications and reached max mentees" do
      it "capacity reach error message" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        mentor.mentee_count = 3
        mentor.save_changes
        spec_get_path_with_sessions_successful("/mentor/applications",
        { "rack.session" => { logged_in: true, role: mentor.role, username: mentor.username } })
        expect(last_response.body).to include("Mentor capacity reached. Cannot accept more mentees.")
      end
    end

    context "when applications with mentor's username is found" do
      it "shows application's  data" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        spec_get_path_with_sessions_successful("/mentor/applications",
        { "rack.session" => { logged_in: true, role: mentor.role, username: mentor.username } })
        expect(last_response.body).to include(application.justification)
        expect(last_response.body).to include(application.mentee_username)
      end

      it "shows multiple applications' data" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee1 = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentee2 = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application1 = spec_new_default_application_with_mentor_and_mentee(mentor, mentee1)
        application2 = spec_new_default_application_with_mentor_and_mentee(mentor, mentee2)
        spec_get_path_with_sessions_successful("/mentor/applications",
        { "rack.session" => { logged_in: true, role: mentor.role, username: mentor.username } })
        expect(last_response.body).to include(application1.justification)
        expect(last_response.body).to include(application1.mentee_username)
        expect(last_response.body).to include(application2.justification)
        expect(last_response.body).to include(application2.mentee_username)
      end
    end
  end

  describe "POST /mentor/accept/:mentee_username" do
    context "when not logged_in" do
      it "redirects to login page" do
        username = "mentor"
        spec_post_and_redirect_to_login("/mentor/accept/#{username}", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is different than Mentor" do
      it "redirects to login page" do
        username = "admin"
        spec_post_and_redirect_to_login("/mentor/accept/#{username}", { "rack.session" => { role: "Admin" } })
      end
  
      it "redirects to login page" do
        username = "mentee"
        spec_post_and_redirect_to_login("/mentor/accept/#{username}", { "rack.session" => { role: "Mentee" } })
      end
    end
  
    context "when sessions are valid but application doesn't exist in the database" do
      it "does not accept any application and redirects to get path version" do
        username = "not_user"
        post "/mentor/accept/#{username}", {}, { "rack.session" => { logged_in: true, role: "Mentor" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/mentor/applications")
      end
    end
  
    context "when sessions are valid and application exists in the database" do
      it "accepts application and redirects to get path version" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
  
        post "/mentor/accept/#{mentee.username}", {},
             { "rack.session" => { logged_in: true, role: "Mentor", username: mentor.username } }
  
        application = Application.where(mentor_username: mentor.username,
                                        mentee_username: mentee.username).first
        expect(application.status).to eq("accepted")
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/mentor/applications")
      end
    end
  end

  describe "POST /mentor/decline/:mentee_username" do
    context "when not logged_in" do
      it "redirects to login page" do
        username = "mentor"
        spec_post_and_redirect_to_login("/mentor/decline/#{username}", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is different than Mentor" do
      it "redirects to login page" do
        username = "admin"
        spec_post_and_redirect_to_login("/mentor/decline/#{username}", { "rack.session" => { role: "Admin" } })
      end
  
      it "redirects to login page" do
        username = "mentee"
        spec_post_and_redirect_to_login("/mentor/decline/#{username}", { "rack.session" => { role: "Mentee" } })
      end
    end
  
    context "when sessions are valid but application doesn't exist in the database" do
      it "does not decline any application and redirects to get path version" do
        username = "not_user"
        post "/mentor/decline/#{username}", {}, { "rack.session" => { logged_in: true, role: "Mentor" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/mentor/applications")
      end
    end
  
    context "when sessions are valid and application exists in the database" do
      it "declines application and redirects to get path version" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
  
        post "/mentor/decline/#{mentee.username}", {},
             { "rack.session" => { logged_in: true, role: "Mentor", username: mentor.username } }
  
        application = Application.where(mentor_username: mentor.username,
                                        mentee_username: mentee.username).first
        expect(application.status).to eq("declined")
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/mentor/applications")
      end
    end
  end

  describe "POST /mentor/report/:mentee_username" do
    context "when not logged in" do
      it "redirects to login page" do
        reported_username = "user"
        spec_post_and_redirect_to_login("/mentor/report/#{reported_username}", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is different" do
      it "redirects to login page" do
        reported_username = "mentee"
        spec_post_and_redirect_to_login("/mentor/report/#{reported_username}", { "rack.session" => { role: "Admin" } })
      end
  
      it "redirects to login page" do
        reported_username = "mentee"
        spec_post_and_redirect_to_login("/mentor/report/#{reported_username}", { "rack.session" => { role: "Mentee" } })
      end
    end
  
    context "when logged in as Mentor with valid report values" do
      it "creates a new report and redirects to mentor applications path" do
        reported_username = "mentee"
        post "/mentor/report/#{reported_username}", {reason: "reason"},
          { "rack.session" => { logged_in: true, role: "Mentor", username: "mentor" } }
        report = Report.where(reported_user: reported_username).first
        
        expect(report.reporter).to eq("mentor")
        expect(report.reported_user).to eq("mentee")
        expect(report.role).to eq("Mentee")
        expect(report.reason).to eq("reason")
        expect(last_response).to be_redirect
        expect(last_response.location).to include("/mentor/applications")
      end
    end
  end
end