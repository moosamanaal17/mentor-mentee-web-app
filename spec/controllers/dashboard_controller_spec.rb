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
        user = spec_new_default_user
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Pending Users")
      end

      it "shows unverified user data" do
        user = spec_new_default_user
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Pending Users")
        expect(last_response.body).to include(user.username)
        expect(last_response.body).to include(user.email)
      end

      it "shows multiple unverified users data" do
        user1 = add_user_to_db("user1", "a@gmail.com", "pass", "pass", "2nd year", "Mentor")
        user2 = add_user_to_db("user2", "a@gmail.com", "pass", "pass", "2nd year", "Mentor")
        user3 = add_user_to_db("user3", "a@gmail.com", "pass", "pass", "2nd year", "Mentor")
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Pending Users")
        expect(last_response.body).to include(user1.username)
        expect(last_response.body).to include(user2.email)
        expect(last_response.body).to include(user3.role)
      end
    end

    context "when logged in as Admin with no available admins" do
      it "shows no admin message" do
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("No admin accounts found.")
      end
    end

    context "when logged in as Admin with available admins" do
      it "shows admin data" do
        user = add_user_to_db("user", "a@gmail.com", "pass", "pass", "", "Admin")
        user.verified = true
        user.save_changes
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("All Current Admins")
        expect(last_response.body).to include(user.username)
        expect(last_response.body).to include(user.email)
      end

      it "shows multiple admins data" do
        user1 = add_user_to_db("user1", "a@gmail.com", "pass", "pass", "2nd year", "Admin")
        user1.verified = true
        user1.save_changes
        user2 = add_user_to_db("user2", "a@gmail.com", "pass", "pass", "2nd year", "Admin")
        user2.verified = true
        user2.save_changes
        user3 = add_user_to_db("user3", "a@gmail.com", "pass", "pass", "2nd year", "Admin")
        user3.verified = true
        user3.save_changes
        spec_get_path_with_sessions_successful("/admin/dashboard", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("All Current Admins")
        expect(last_response.body).to include(user1.username)
        expect(last_response.body).to include(user2.email)
        expect(last_response.body).to include(user3.username)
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
  end
end