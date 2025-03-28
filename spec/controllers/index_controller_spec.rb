RSpec.describe "login controller" do
  describe "GET /" do
    context "when not logged in" do
      it "it redirects to login page" do
        get "/"
        expect(last_response).to be_redirect
        expect(last_response.location).to end_with("/login")
      end
    end

    context "when logged in" do
      it "says you are now logged in" do
        get "/", {}, { "rack.session" => { logged_in: true } }
        expect(last_response).to be_ok
        expect(last_response.body).to include("You are now logged in")
      end
    end
  end
end