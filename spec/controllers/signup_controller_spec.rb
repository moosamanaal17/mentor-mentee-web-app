RSpec.describe "signup controllers" do
  describe "GET /signup" do
    context "when logged in" do
      it "redirects to dashboard" do
        spec_get_and_redirect_to_dashboard("/signup", { "rack.session" => { logged_in: true}})
      end
    end

    context "when logged in" do
      it "shows signup page" do
        get "/signup"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Create your profile")
      end
    end
  end

  describe "POST /signup" do
    context "when terms are not accepted" do
      it "loads the signup page again and shows an error" do
        post "/signup", "terms" => "off"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Terms & Conditions must be accepted")
      end
    end

    context "when user params are not valid" do
      it "loads page again and shows a cannot be empty error" do
        post "/signup", "username" => "", "terms" => "on"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("cannot be empty")
      end

      it "loads page again and shows an email is not valid error" do
        post "/signup", "email" => "invalid_email", "terms" => "on"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Email not valid")
      end

      it "loads page again and shows a password matching error" do
        post "/signup", "password" => "pass", "confirm_password" => "notpass", "terms" => "on"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Password doesn't match")
      end

      it "loads page again and shows a can't be a mentor in 1st year error" do
        post "/signup", "year_of_study" => "1st year", "role" => "Mentor", "terms" => "on"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Role can't be a mentor in 1st year")
      end

      it "loads page again and shows a mentee can only be in 1st year error" do
        post "/signup", "year_of_study" => "2nd year", "role" => "Mentee", "terms" => "on"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Role can only be a mentee in 1st year")
      end
    end

    context "when all inputs are valid" do
      it "redirects to login page" do
        post "/signup", "username" => "user", "email" => "a@gmail.com", "password" => "pass",
        "confirm_password" => "pass", "year_of_study" => "1st year", "role" => "Mentee", "terms" => "on"

        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end

      it "redirects to login and sets verified to true" do
        post "/signup", "username" => "user", "email" => "a@gmail.com", "password" => "pass",
        "confirm_password" => "pass", "year_of_study" => "", "role" => "Admin", "terms" => "on"
      
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
        user = User.first(username: "user")
        expect(user).not_to be_nil
        expect(user.verified).to be true
      end
    end
  end

  describe "GET /admin_signup" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin_signup", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin_signup", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin_signup", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Admin" do
      it "shows admin singup" do
        spec_get_path_with_sessions_successful("/admin_signup", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Create new Admin")
      end
    end
  end

  describe "POST /admin_signup" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_post_and_redirect_to_login("/admin_signup", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_post_and_redirect_to_login("/admin_signup", { "rack.session" => { role: "Mentor" } })
      end

      it "redirects to login page" do
        spec_post_and_redirect_to_login("/admin_signup", { "rack.session" => { role: "Mentee" } })
      end
    end

    context "when logged in as Admin" do
      it "shows admin singup" do
        spec_post_path_with_sessions_successful("/admin_signup", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Create new Admin")
      end
    end

    context "when passwords do not match" do
      it "shows an error message" do
        post "/admin_signup", { "password" => "pass", "confirm_password" => "notpass" },
        { "rack.session" => { logged_in: true, role: "Admin" } }
    
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Passwords do not match")
      end
    end

    context "when an admin is created with an already used email" do
      it "successfully creates a new admin with a different username" do
        user = add_user_to_db("admin", "admin@gmail.com", "pass", "pass", "", "Admin")
        post "/admin_signup", { "email" => "admin@gmail.com", "password" => "pass", "confirm_password" => "pass" },
        { "rack.session" => { logged_in: true, role: "Admin" } }

        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("new admin created successfully")
        expect(last_response.body).to include("Username is admin1")
      end
    end

    context "when a inputs are valid" do
      it "successfully creates a new admin and shows message with username" do
        post "/admin_signup", { "email" => "admin@gmail.com", "password" => "pass", "confirm_password" => "pass" },
        { "rack.session" => { logged_in: true, role: "Admin" } }

        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("new admin created successfully")
        expect(last_response.body).to include("Username is admin")
      end
    end
  end
end