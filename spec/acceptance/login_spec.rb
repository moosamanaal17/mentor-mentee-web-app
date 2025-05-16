RSpec.describe "try to login" do
  context "given params are passed and user has previously signup successfully" do
    context "when params dont match with any user" do
      it "then reloads page and shows error" do
        visit "/signup"
        fill_in "username", with: "mentor"
        fill_in "email", with: "mentor@gmail.com"
        fill_in "password", with: "mentor"
        fill_in "confirm_password", with: "mentor"
        select "2nd year", from: "year_of_study"
        choose "Mentor"
        check("terms", allow_label_click: true)
        click_button "Create Profile"

        fill_in "username", with: "not_user"
        fill_in "password", with: "not_pass"
        click_button "Login"
        expect(current_path).to eq("/login")
        expect(page).to have_content "Username/Password combination incorrect"
      end
    end

    context "when user is not verfied and role is mentor" do
      it "then reloads page and shows error" do
        visit "/signup"
        fill_in "username", with: "mentor"
        fill_in "email", with: "mentor@gmail.com"
        fill_in "password", with: "mentor"
        fill_in "confirm_password", with: "mentor"
        select "2nd year", from: "year_of_study"
        choose "Mentor"
        check("terms", allow_label_click: true)
        click_button "Create Profile"

        fill_in "username", with: "mentor"
        fill_in "password", with: "mentor"
        click_button "Login"
        expect(current_path).to eq("/login")
        expect(page).to have_content("Account pending admin verification")
      end
    end

    context "when user has been verfied and role is not admin" do
      it "then redirects to profile" do
        visit "/signup"
        fill_in "username", with: "mentor"
        fill_in "email", with: "mentor@gmail.com"
        fill_in "password", with: "mentor"
        fill_in "confirm_password", with: "mentor"
        select "2nd year", from: "year_of_study"
        choose "Mentor"
        check("terms", allow_label_click: true)
        click_button "Create Profile"
        
        user = User.where(username: "mentor").first
        user.verified = true
        user.save_changes

        fill_in "username", with: "mentor"
        fill_in "password", with: "mentor"
        click_button "Login"

        expect(current_path).to eq("/profile")
        expect(page).to have_content("Your Profile")
      end
    end

    context "when user has been verfied and role is admin" do
      it "then redirects to admin dashboard" do
        admin = spec_new_default_user_with_year_and_role("", "Admin")
        visit "/login"

        fill_in "username", with: "admin"
        fill_in "password", with: "pass"
        click_button "Login"

        expect(current_path).to eq("/admin/dashboard")
        expect(page).to have_content("Admin Dashboard")
      end
    end
  end
end