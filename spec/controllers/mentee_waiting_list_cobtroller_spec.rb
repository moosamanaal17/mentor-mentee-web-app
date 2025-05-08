describe "GET /mentee/waiting-list" do
  context "when not logged in" do
    it "redirects to login page" do
      spec_get_and_redirect_to_login("/mentee/waiting-list", { "rack.session" => { logged_in: false } })
    end
  end

  context "when session role is not Mentor" do
    it "redirects to login page" do
      spec_get_and_redirect_to_login("/mentee/waiting-list", { "rack.session" => { role: "Admin" } })
    end

    it "redirects to login page" do
      spec_get_and_redirect_to_login("/mentee/waiting-list", { "rack.session" => { role: "Mentee" } })
    end
  end

  context "when logged in as Mentor" do
    it "loads the waiting list page" do
      spec_get_path_with_sessions_successful("/mentee/waiting-list",
        { "rack.session" => { logged_in: true, role: "Mentor" } })
      expect(last_response.body).to include("Mentees on Waiting List")
    end
  end

  context "when waiting list has no applications" do
    it "shows no applications message" do
      spec_get_path_with_sessions_successful("/mentee/waiting-list",
        { "rack.session" => { logged_in: true, role: "Mentor" } })
      expect(last_response.body).to include("No unmatched mentees on the waiting list.")
    end
  end

  context "when waiting list has applications" do
    it "shows applications from waiting list" do
      mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
      mentee1 = spec_new_default_user_with_year_and_role("1st year", "Mentee")
      mentee1.background = "background"
      mentee1.save_changes
      mentee2 = spec_new_default_user_with_year_and_role("1st year", "Mentee")
      mentee2.goals = "goals"
      mentee2.save_changes
      application1 = spec_new_default_application_with_mentor_and_mentee(mentor, mentee1)
      application1.status = "waiting"
      application1.save_changes
      application2 = spec_new_default_application_with_mentor_and_mentee(mentor, mentee2)
      application2.created_at = Time.now - 8 * 24 * 60 * 60
      application2.save_changes

      spec_get_path_with_sessions_successful("/mentee/waiting-list",
        { "rack.session" => { logged_in: true, role: "Mentor" } })

      expect(last_response.body).to include(mentee1.background)
      expect(last_response.body).to include(mentee2.goals)
      expect(last_response.body).to include(application1.justification)
      expect(last_response.body).to include(application1.created_at.strftime("%d %b %Y"))
      expect(last_response.body).to include(application2.created_at.strftime("%d %b %Y"))
    end
  end
end