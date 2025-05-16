RSpec.describe "admin reports controller" do
  describe "GET /admin/reports" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/reports", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is not Admin" do
      it "redirects to login page if role is Mentor" do
        spec_get_and_redirect_to_login("/admin/reports", { "rack.session" => { logged_in: true, role: "Mentor" } })
      end

      it "redirects to login page if role is Mentee" do
        spec_get_and_redirect_to_login("/admin/reports", { "rack.session" => { logged_in: true, role: "Mentee" } })
      end
    end

    context "when logged in as Admin and there are no reports" do
      it "shows empty report message" do
        spec_get_path_with_sessions_successful("/admin/reports", { "rack.session" => { logged_in: true, role: "Admin" } })

        expect(last_response.body).to include("Reported Users")
        expect(last_response.body).to include("No user reports submitted.")
      end
    end

    context "when logged in as Admin and reports exist" do
      it "shows grouped reports by reported user" do
        reporter = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        reported = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        Report.create(reported_user: reported.username, reporter: reporter.username, role: reported.role, reason: "Harassment")
        Report.create(reported_user: reported.username, reporter: reporter.username, role: reported.role, reason: "Spam")

        spec_get_path_with_sessions_successful("/admin/reports", { "rack.session" => { logged_in: true, role: "Admin" } })

        expect(last_response.body).to include(reported.username)
        expect(last_response.body).to include("Harassment")
        expect(last_response.body).to include("Spam")
      end
    end
  end

  describe "POST /admin/flag/:username" do
    context "when not logged in" do
      it "redirects to login page" do
        username = "testuser"
        post "/admin/flag/#{username}", { reason: "Inappropriate content" }, { "rack.session" => { logged_in: false } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end
  
    context "when session role is not Admin" do
      it "redirects to login page" do
        username = "testuser"
        post "/admin/flag/#{username}", { reason: "Inappropriate content" }, { "rack.session" => { logged_in: true, role: "Mentee" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end
  
    context "when session is valid and the user exists" do
      it "flags the user and increments the flag count" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
  
        post "/admin/flag/#{mentee.username}", { reason: "Inappropriate content" }, { "rack.session" => { logged_in: true, role: "Admin", username: admin.username } }
        mentee = User.where(username: mentee.username).first
  
        flagged_user = FlaggedUser.where(username: mentee.username).first
        expect(flagged_user.reason).to eq("Inappropriate content")
        expect(flagged_user.flagged_by).to eq(admin.username)
        expect(mentee.flag_count).to eq(1)
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end
    end
  end

  describe "POST /admin/ignore" do
    context "when not logged in" do
      it "redirects to the login page" do
        spec_post_and_redirect_to_login("/admin/ignore", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is not Admin" do
      it "redirects to the login page" do
        spec_post_and_redirect_to_login("/admin/ignore", { "rack.session" => { role: "Mentor" } })
      end
    end
  
    context "when session is valid" do
      it "successfully ignores a report" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        reporter = "reporter_username"
        reported_user = "reported_user_username"
        Report.create(reporter: reporter, reported_user: reported_user, reason: "Spam", created_at: Time.now)
  
        post "/admin/ignore", { reporter: reporter, reported_user: reported_user },
             { "rack.session" => { logged_in: true, role: "Admin", username: admin.username } }
  
        expect(Report.where(reporter: reporter, reported_user: reported_user).count).to eq(0)
        
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with ("/admin/reports")
      end
    end
  end
end