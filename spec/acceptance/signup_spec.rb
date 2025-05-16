RSpec.describe "try to signup" do
  context "given a new user is added" do
    context "when a param is empty" do
      it "reloads and shows an error" do
        visit "/signup"
        fill_in "username", with: ""

        click_button "Create Profile"
        expect(current_path).to eq("/signup")
        expect(page).to have_content("Username cannot be empty")
      end
    end

    context "when a param is invalid" do
      it "reloads and shows an error" do
        visit "/signup"
        fill_in "email", with: "not_email"

        click_button "Create Profile"
        expect(current_path).to eq("/signup")
        expect(page).to have_content("Email not valid")
      end
    end

    context "when all params on signup are valid" do
      it "then redirects to login page" do
        visit "/signup"
        fill_in "username", with: "mentor"
        fill_in "email", with: "mentor@gmail.com"
        fill_in "password", with: "mentor"
        fill_in "confirm_password", with: "mentor"
        select "2nd year", from: "year_of_study"
        choose "Mentor"
        check("terms", allow_label_click: true)
  
        click_button "Create Profile"
        expect(current_path).to eq("/login")
        expect(page).to have_content("Welcome!")
      end
    end
  end
end