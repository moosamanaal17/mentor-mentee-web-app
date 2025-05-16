RSpec.describe "Mentee User Flow", type: :feature do
  before(:each) do
    mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
    visit "/login"
    fill_in "username", with: mentee.username
    fill_in "password", with: "pass"
    click_button "Login"
    expect(current_path).to eq("/profile")

    click_link "Dashboard"
    expect(current_path).to eq("/mentee/dashboard")
  end

  context "given mentee has correctly logged in" do
    context "when accessing mentee-specific pages" do
      it "can view the profile" do
        visit "/profile"
        expect(page).to have_content "Your Profile"
      end

      it "can view available mentors" do
        visit "/mentors"
        expect(page).to have_content "Available Mentors"
      end

      it "can view assigned mentor" do
        visit "/mentee/match"
        expect(page).to have_content "Your assigned mentors"
      end
    end

    context "when mentee navigates through multiple routes and returns to dashboard" do
      it "visits all pages using links and ends on dashboard" do
        click_link "Browse Available Mentors"
        expect(page).to have_content "Available Mentors"
        click_link "Back to Dashboard"

        click_link "View Your Mentor"
        expect(page).to have_content "Your assigned mentors"
        click_link "Back"

        click_link "View Profile"
        expect(page).to have_content "Your Profile"
        click_link "Dashboard"

        expect(page).to have_content "Welcome, Mentee!"
      end
    end
  end
end