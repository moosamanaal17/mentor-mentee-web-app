RSpec.describe "mentor withdraw controller" do
  describe "GET /mentor/withdraw/:mentee_username" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/mentor/withdraw/mentee1", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is not Mentor" do
      it "redirects to login page if role is Mentee" do
        spec_get_and_redirect_to_login("/mentor/withdraw/mentee1", { "rack.session" => { role: "Mentee" } })
      end
  
      it "redirects to login page if role is Admin" do
        spec_get_and_redirect_to_login("/mentor/withdraw/mentee1", { "rack.session" => { role: "Admin" } })
      end
    end
  
    context "when logged in as Mentor" do
      it "renders the withdraw request form" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        get "/mentor/withdraw/mentee1", {}, { "rack.session" => { logged_in: true, role: "Mentor", username: mentor.username } }
  
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Request Withdrawal")
      end
    end
  end

  describe "POST /mentor/withdraw/:mentee_username" do
    context "when justification is empty" do
      it "renders the withdrawal form again with error" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        post "/mentor/withdraw/mentee1", { justification: "" }, 
          { "rack.session" => { logged_in: true, role: "Mentor", username: mentor.username } }
  
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Request Withdrawal")
        expect(last_response.body).to include("Justification required.")
      end
    end
  
    context "when justification is valid" do
      it "creates a withdrawal request and redirects to mentor dashboard" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        post "/mentor/withdraw/mentee1", { justification: "justification" }, 
          { "rack.session" => { logged_in: true, role: "Mentor", username: mentor.username } }
  
        withdrawal = Withdrawal.where(requester: mentor.username, target: "mentee1").first
  
        expect(withdrawal).not_to be_nil
        expect(withdrawal.justification).to eq("justification")
        expect(withdrawal.status).to eq("pending")
        expect(last_response).to be_redirect
        expect(last_response.location).to include("/mentor/dashboard")
      end
    end
  end
end