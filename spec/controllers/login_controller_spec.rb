RSpec.describe "login controller" do
  describe "GET /login" do
    it "it is in the correct route" do
      get "/login"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include("Log in")
    end
  end
end