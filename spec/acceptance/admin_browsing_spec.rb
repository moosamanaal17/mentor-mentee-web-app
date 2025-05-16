RSpec.describe "Admin User Flow", type: :feature do
  context ""

  before(:each) do
    admin = spec_new_default_user_with_year_and_role("", "Admin")
    visit "/login"
    fill_in "username", with: admin.username
    fill_in "password", with: "pass"
    click_button "Login"
    expect(current_path).to eq("/admin/dashboard")
  end

  context "given admin have correctly login routes" do
    context "when it goes a route with only admin access" do
      it "can view the admin signup page" do
        visit "/admin_signup"
        expect(page).to have_content "Create new Admin"
      end

      it "can view the admin dashboard with pending users" do
        visit "/admin/dashboard"
        expect(page).to have_content "Pending Users"
      end

      it "can view mentees" do
        visit "/admin/users/mentees"
        expect(page).to have_content "All Mentees"
      end

      it "can view mentors" do
        visit "/admin/users/mentors"
        expect(page).to have_content "All Mentors"
      end

      it "can view reports" do
        visit "/admin/reports"
        expect(page).to have_content "Reported Users"
      end

      it "can view archived users" do
        visit "/admin/archived_users"
        expect(page).to have_content "Archived Users"
      end

      it "can view reassign page" do
        visit "/admin/reassign"
        expect(page).to have_content "All Current Mentor-Mentee Matches" 
      end
    end

    context "when admin goes thourgh multiple routes but ends on admin dashboard" do
      it "logs in and navigates through all admin pages via links" do
        click_link "Go to Admin Signup Form"
        expect(page).to have_content "Create new Admin"
        click_link "Back to dashboard"

        click_link "All Mentors"
        expect(page).to have_content "All Mentors"
        click_link "Back to Dashboard"

        click_link "All Mentees"
        expect(page).to have_content "All Mentees"
        click_link "Back to Dashboard"

        click_link "Review Withdrawal Requests"
        expect(page).to have_content "Pending Withdrawal Requests"
        click_link "Back to Admin Dashboard"

        click_link "Review User Reports"
        expect(page).to have_content "Reported Users"
        click_link "Back to Dashboard"

        click_link "Manually Reassign Mentees"
        expect(page).to have_content "All Current Mentor-Mentee Matches"
        click_link "Back to Dashboard"

        click_link "View Admin List"
        expect(page).to have_content "All Current Admins"
        click_link "Back to Dashboard"

        click_link "View Archived Users"
        expect(page).to have_content "Archived Users"
        click_link "Back to Dashboard"

        click_link "View Profile"
        expect(page).to have_content "Your Profile"
        click_link "Dashboard"

        expect(page).to have_content "Admin Dashboard: Account Management"
      end
    end
  end
end