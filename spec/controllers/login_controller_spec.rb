RSpec.describe "login controller" do
  describe "GET /login" do
    context "before any attempt to login" do
      it "is in the correct route" do
        get "/login"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Log in")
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
  
    context "with an unverified user" do
      it "needs admin verification" do
        user = add_user_to_db("user", "a@gmail.com", "pass", "pass", "2nd year", "Mentor")
        user.save_changes
        spec_post_login_with_username_and_password(user.username, "pass")

        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Account pending admin verification")
      end
    end

    context "with a valid user and role" do
      it "redirects to admin dashboard" do
        user = add_user_to_db("user", "a@gmail.com", "pass", "pass", "3rd year", "Admin")
        spec_verify_user(user)
        spec_post_login_with_username_and_password(user.username, "pass")

        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/admin/dashboard")
      end

      it "redirects to profile for mentors and mentees" do
        user = add_user_to_db("user", "a@gmail.com", "pass", "pass", "2nd year", "Mentor")
        spec_verify_user(user)
        spec_post_login_with_username_and_password(user.username, "pass")
    
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/profile")
      end
    end
  end
end