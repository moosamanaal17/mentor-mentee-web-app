RSpec.describe "admin withdrawals controller" do
  describe "GET /admin/withdrawals" do
    context "when not logged in" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/withdrawals", { "rack.session" => { logged_in: false } })
      end
    end
  
    context "when session role is not Admin" do
      it "redirects to login page" do
        spec_get_and_redirect_to_login("/admin/withdrawals", { "rack.session" => { logged_in: true, role: "Mentor" } })
      end
    end
  
    context "when logged in as Admin with no pending withdrawals" do
      it "loads page and shows no request pending message" do
        spec_get_path_with_sessions_successful("/admin/withdrawals", { "rack.session" => { logged_in: true, role: "Admin" } })
        expect(last_response.body).to include("Pending Withdrawal Requests")
        expect(last_response.body).to include("No withdrawal request at the moment")
      end
    end

    context "when logged in as Admin with pending withdrawals" do
      it "displays pending withdrawal requests" do
        Withdrawal.create(requester: "mentor", target: "mentee", role: "Mentor",
          justification: "justification", status: "pending")
        spec_get_path_with_sessions_successful("/admin/withdrawals", { "rack.session" => { logged_in: true, role: "Admin" } })

        expect(last_response.body).to include("mentee")
        expect(last_response.body).to include("mentor")
        expect(last_response.body).to include("Mentor")
        expect(last_response.body).to include("justification")
      end
    end
  end

  describe "POST /admin/withdrawals/:id/approve" do
    it "approves withdrawal with matches id and redirects to admin withdrawals" do
      withdrawal = Withdrawal.create(requester: "mentor", target: "mentee", role: "Mentor",
        justification: "justification", status: "pending")
      post "/admin/withdrawals/#{withdrawal.id}/approve", {}, { "rack.session" => { logged_in: true, role: "Admin" } }
      withdrawal = Withdrawal.where(id: withdrawal.id).first

      expect(withdrawal.status).to eq("approved")
      expect(last_response).to be_redirect
      expect(last_response.location).to end_with("/admin/withdrawals")
    end
  end

  describe "POST /admin/withdrawals/:id/deny" do
    it "denies the withdrawal with matching id and redirects to admin withdrawals" do
      withdrawal = Withdrawal.create(requester: "mentor", target: "mentee", role: "Mentor",
        justification: "justification", status: "pending")
      post "/admin/withdrawals/#{withdrawal.id}/deny", {}, { "rack.session" => { logged_in: true, role: "Admin" } }
      withdrawal = Withdrawal.where(id: withdrawal.id).first
      
      expect(withdrawal.status).to eq("denied")
      expect(last_response).to be_redirect
      expect(last_response.location).to end_with("/admin/withdrawals")
    end
  end
end