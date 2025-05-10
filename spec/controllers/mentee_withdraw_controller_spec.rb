RSpec.describe "mentee withdraw controller" do
  describe "GET /mentee/withdraw" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/withdraw", { "rack.session" => { logged_in: false } })
      end
    end

    context "when session role is different" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/withdraw", { "rack.session" => { role: "Admin" } })
      end

      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentee/withdraw", { "rack.session" => { role: "Mentor" } })
      end
    end

    context "when logged in as Mentee and not matched yet" do
      it "redirects to mentee dashboard" do
        get "/mentee/withdraw", {}, { "rack.session" => { logged_in: true, role: "Mentee" } }
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/mentee/dashboard")
      end
    end

    context "when logged in as Mentee and matched" do
      it "shows page title and no mentors to requets a withdraw" do
        match = Match.create(mentor_username: "mentor", mentee_username: "mentee")
        spec_get_path_with_sessions_successful("/mentee/withdraw",
         { "rack.session" => { logged_in: true, role: "Mentee", username: "mentee" } })
        expect(last_response.body).to include("Request Withdrawal")
      end
    end
  end

  describe "POST /mentee/withdraw" do
    context "when justification is empty" do
      it "renders the withdrawal form again with an error message" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        post "/mentee/withdraw", { mentor_username: mentor.username, justification: "" }, 
          { "rack.session" => { logged_in: true, role: "Mentee", username: mentee.username } }
        
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Request Withdrawal")
        expect(last_response.body).to include("Justification required.")
      end
    end

    context "when justification is valid" do
      it "creates a withdrawal request and redirects to dashboard" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
  
        post "/mentee/withdraw", { mentor_username: mentor.username, justification: "justification" }, 
          { "rack.session" => { logged_in: true, role: "Mentee", username: mentee.username } }
  
        withdrawal = Withdrawal.where(requester: mentee.username, target: mentor.username).first
  
        expect(withdrawal).not_to be_nil
        expect(withdrawal.justification).to eq("justification")
        expect(withdrawal.status).to eq("pending")
        expect(last_response).to be_redirect
        expect(last_response.location).to include("/mentee/dashboard")
      end
    end
  end
end
