RSpec.describe "login controller" do
  describe "GET /login" do
    context "before any attempt to login" do
      it "is in the correct route" do
        get "/login"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Welcome!")
      end
    end

    context "after successful login" do
      it "redirects to dashboard" do
        get "/login", {}, { "rack.session" => { logged_in: true } }
        spec_redirect_to_dashboard
      end
    end
  end

  describe "POST /login" do
    context "with an invalid username/password" do
      it "displays an error message" do
        spec_post_login_with_username_and_password("notuser", "notpass")

        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Username/Password combination incorrect")
      end
    end
  
    context "wwhen login is successful but user is unverified" do
      it "needs admin verification" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentee.verified = false
        mentee.save_changes
        spec_post_login_with_username_and_password(mentee.username, "pass")

        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Account pending admin verification")
      end
    end

    context "when login is successful and user is verified" do
      it "sets session with user data" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        spec_post_login_with_username_and_password(admin.username, "pass")

        session = last_request.env["rack.session"]
        expect(session[:logged_in]).to be true
        expect(session[:username]).to eq(admin.username)
        expect(session[:email]).to eq(admin.email)
        expect(session[:role]).to eq(admin.role)
      end

      it "redirects to / if user role is not recognized" do
        user = spec_new_default_user_with_year_and_role("", "Admin")
        user.role = "Not_role"
        user.save_changes
      
        spec_post_login_with_username_and_password(user.username, "pass")
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/")
      end

      it "redirects to admin dashboard" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        spec_post_login_with_username_and_password(admin.username, "pass")

        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end

      it "redirects to profile for mentors" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_post_login_with_username_and_password(mentor.username, "pass")
    
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/profile")
      end

      it "redirects to profile for mentees" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        spec_post_login_with_username_and_password(mentee.username, "pass")
    
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/profile")
      end
    end
  end
end