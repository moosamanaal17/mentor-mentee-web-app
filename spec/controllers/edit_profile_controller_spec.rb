RSpec.describe "edit_profile controller" do
  describe "GET /profile/edit" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/profile/edit", { "rack.session" => { logged_in: false } })
      end
    end

    context "when logged in" do
      it "shows edit profile page" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_get_path_with_sessions_successful("/profile/edit",
        { "rack.session" => {logged_in: true, username: mentor.username} })
        expect(last_response.body).to include("Edit Profile")
      end
    end
  end

  describe "POST /profile/edit" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_post_and_redirect_to_login("/profile/edit", { "rack.session" => { logged_in: false } })
      end
    end

    context "when logged in" do
      it "shows edit profile page" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        spec_post_path_with_sessions_successful("/profile/edit",
          { "rack.session" => { logged_in: true, username: mentor.username} })
        expect(last_response.body).to include("Edit Profile")
      end
    end

    context "when edit profile params are not valid" do
      it "loads page and shows profile pic errors" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        tempfile = Tempfile.new(["test", ".txt"])
        tempfile.write("A" * (1024))
        tempfile.rewind
        post "/profile/edit", { "profile_pic" => { tempfile: tempfile, filename: "invalid_file.txt" } },
          { "rack.session" => { logged_in: true, username: mentor.username} }

        expect(last_response.body).to include("Please fix the following:")
        expect(last_response.body).to include("is an invalid file type")
        tempfile.close
        tempfile.unlink
      end

      it "loads page and shows mentee capacity errors" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        post "/profile/edit", { "mentee_capacity" => "0" },
          { "rack.session" => { logged_in: true, username: mentor.username} }

        expect(last_response.body).to include("Please fix the following:")
        expect(last_response.body).to include("must be a positive number")
      end
    end

    context "when edit profile params are valid" do
      it "changes user data and redirects to profile" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        post "/profile/edit", { "background" => "background", "goals" => "goals", "mentee_capacity" => "5" },
          { "rack.session" => { logged_in: true, username: mentor.username} }
        mentor = User.where(username: mentor.username).first

        expect(mentor.background).to eq("background")
        expect(mentor.goals).to eq("goals")
        expect(mentor.mentee_capacity).to eq(5)
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/profile")
      end
    end
  end
end