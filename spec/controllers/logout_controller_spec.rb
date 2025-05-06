RSpec.describe "logout controller" do
  describe "GET /logout" do
    context "with sessions filled or not" do
      it "shows logout page" do
        get "/logout"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Logged out")
      end

      it "clears sessions and shows logout page" do
        get "/logout", {}, { "rack.session" => { logged_in: true, role: "Mentor" }}

        session = last_request.env["rack.session"]
        expect(session[:logged_in]).to be_nil
        expect(session[:role]).to be_nil
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Logged out")
      end
    end
  end
end
