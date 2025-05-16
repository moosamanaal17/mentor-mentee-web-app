RSpec.describe "signup controllers" do
  describe "GET /signup" do
    context "when not logged in" do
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

      it "does not show any error" do
        get "/signup"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Create your profile")
        expect(last_response.body).not_to include("Terms & Conditions must be accepted")
        expect(last_response.body).not_to include("cannot be empty")
      end
    end
  end

  describe "POST /signup" do
    context "when there are errors" do
      it "loads the signup page again and shows a highlight for errors" do
        post "/signup", "email" => "invalid_email", "username" => "", "terms" => "off"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Terms & Conditions must be accepted")
        expect(last_response.body).to include("Please correct the information below")
        expect(last_response.body).to include("cannot be empty")
        expect(last_response.body).to include("Email not valid")
      end
    end

    context "when terms are not accepted" do
      it "loads the signup page again and shows an error" do
        post "/signup", "terms" => "off"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Terms & Conditions must be accepted")
      end
    end

    context "when user params are not valid" do
      it "loads page again and shows a cannot be empty error" do
        post "/signup", "username" => ""
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("cannot be empty")
      end

      it "loads page again and shows a cannot be empty error" do
        post "/signup", "email" => ""
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("cannot be empty")
      end

      it "loads page again and shows a cannot be empty error" do
        post "/signup", "password" => ""
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("cannot be empty")
      end

      it "loads page again and shows an email is not valid error" do
        post "/signup", "email" => "invalid_email"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Email not valid")
      end

      it "shows an error when username is already taken" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        post "/signup", "username" => "mentee"
      
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Username already taken")
      end

      it "loads page again and shows a password matching error" do
        post "/signup", "password" => "pass", "confirm_password" => "notpass"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Password doesn't match")
      end

      it "loads page again and shows error when role is Mentor or Mentee and year_of_study is empty" do
        post "/signup", "year_of_study" => "", "role" => "Mentor"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Year of study must be selected")
      end

      it "loads page again and shows a can't be a mentor in 1st year error" do
        post "/signup", "year_of_study" => "1st year", "role" => "Mentor"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Role can't be a mentor in 1st year")
      end

      it "loads page again and shows a mentee can only be in 1st year error" do
        post "/signup", "year_of_study" => "2nd year", "role" => "Mentee"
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

    context "when user params are not valid" do
      it "loads page again and shows a cannot be empty error" do
        post "/admin_signup", {"email" => ""}, { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("cannot be empty")
      end

      it "loads page again and shows a cannot be empty error" do
        post "/admin_signup", {"password" => ""}, { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("cannot be empty")
      end

      it "loads page again and shows a password matching error" do
        post "/signup", {"password" => "pass", "confirm_password" => "notpass"},
            { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Password doesn't match")
      end

      it "loads page again and shows a list of signup errors" do
        post "/admin_signup", {"email" => "invalid_ email", "password" => "pass", "confirm_password" => "notpass"},
            { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Please fix the following:")
        expect(last_response.body).to include("password doesn't match")
        expect(last_response.body).to include("not valid")
      end
    end

    context "when user params are valid" do
      it "creates a username from the email" do
        username = "admin"
        post "/admin_signup", {"email" => "#{username}@gmail.com", "password" => "pass", "confirm_password" => "pass"},
            { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("New admin created successfully. Username is #{username}")
      end

      it "ensures uniqueness if username already exists" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        username = "admin"
        post "/admin_signup", {"email" => "#{username}1@gmail.com", "password" => "pass", "confirm_password" => "pass"},
            { "rack.session" => { logged_in: true, role: "Admin" } }
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("New admin created successfully. Username is #{username}1")
      end
    end
  end
end