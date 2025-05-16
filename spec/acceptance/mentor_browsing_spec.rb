RSpec.describe "Mentor User Flow", type: :feature do
  before(:each) do
    mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
    visit "/login"
    fill_in "username", with: mentor.username
    fill_in "password", with: "pass" 
    click_button "Login"
    expect(current_path).to eq("/profile")

    click_link "Dashboard"
    expect(current_path).to eq("/mentor/dashboard")
  end

  context "given mentor has correctly logged in" do
    context "when accessing mentor-specific pages" do
      it "can view the mentor dashboard" do
        visit "/profile"
        expect(page).to have_content "Your Profile"
      end

      it "can view their pending applications" do
        visit "/mentor/applications"
        expect(page).to have_content "Mentee Applications"
      end

      it "can view the waiting list" do
        visit "/mentee/waiting-list"
        expect(page).to have_content "Mentees on Waiting List"
      end

      it "can view their active matches" do
        visit "/mentor/matches"
        expect(page).to have_content "Your Assigned Mentees"
      end
    end

    context "when mentor goes through multiple pages and returns to dashboard" do
      it "navigates through all mentor GET pages via links and ends on dashboard" do
        click_link "View applications"
        expect(page).to have_content "Mentee Applications"
        click_link "Back to Dashboard"
  
        click_link "View Your assigned mentees"
        expect(page).to have_content "Your Assigned Mentees"
        click_link "Back"
  
        click_link "View Waiting List"
        expect(page).to have_content "Waiting List"
        click_link "Back to Dashboard"
  
        click_link "View Profile"
        expect(page).to have_content "Your Profile"
        click_link "Dashboard"
  
        expect(page).to have_content "Welcome, Mentor!"
      end
    end
  end
end