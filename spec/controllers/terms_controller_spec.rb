RSpec.describe "terms controller" do
  describe "GET /terms" do
    it "shows terms page" do
      get "/terms"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include("Terms & Conditions")
    end
  end
end