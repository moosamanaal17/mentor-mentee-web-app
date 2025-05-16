RSpec.describe "Profile Edit", type: :feature do
  before(:each) do
    mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
    
    visit "/login"
    fill_in "username", with: mentor.username
    fill_in "password", with: "pass"
    click_button "Login"

    click_link "Edit Profile"
  end

  context "given the user is logged in and followed the path to edit profile erb" do
    it "loads the profile edit page" do

      expect(current_path).to eq("/profile/edit")
      expect(page).to have_content("Edit Profile")
    end

    context "when data is invalid" do
      it "displays errors and does not update the profile" do
        
        fill_in "username", with: "user"
        fill_in "email", with: "invalidemail"
        fill_in "password", with: "newpassword"
        fill_in "confirm_password", with: "newpassword"
        click_button "Save Profile"
        
        expect(page).to have_content "Please fix the following:"
        expect(page).to have_content "email not valid"
      end
    end

    context "when data is valid" do
      it "updates the profile and redirects to the profile page" do
   
        fill_in "first_name", with: "John"
        fill_in "last_name", with: "Doe"
        fill_in "email", with: "john.doe@example.com"
        fill_in "password", with: "newpassword"
        fill_in "confirm_password", with: "newpassword"
        click_button "Save Profile"

        expect(current_path).to eq("/profile")
        expect(page).to have_content("John Doe")
        expect(page).to have_content("john.doe@example.com")
      end
    end
  end
end