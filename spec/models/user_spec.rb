RSpec.describe User do
  describe "#signup" do
    context "when some params are empty" do
      it "requires a username" do
        spec_param_empty("username")
      end
      
      it "requires an email" do
        spec_param_empty("email")
      end

      it "requires a password" do
        spec_param_empty("password")
      end
    end

    context "when username is already taken" do
      it "gives a repetition error" do
        add_user_to_db("user", "a@gmail.com", "pass", "pass", "2nd year", "Mentor")

        user = add_user_to_db("user", "a@gmail.com", "password", "pass", "2nd year", "Mentor")
        
        expect(user.errors["username"]).to include("already taken")
      end
    end

    context "when email is not valid" do
      it "gives an email error" do
        user = User.new
        user.signup("email" => "notemail")
        expect(user.errors["email"]).to include("not valid")
      end
    end

    context "when passwords do not match" do
      it "gives a password error" do
        user = User.new
        user.signup("password" => "pass", "confirm_password" => "notpass")
        expect(user.errors["password"]).to include("doesn't match")
      end
    end

    context "when role and year_of_study do not match" do
      it "requires year of study if role is mentor" do
        user = spec_new_deafult_user_with_year_and_role("", "Mentor")
        expect(user.errors["year_of_study"]).to include("must be selected")
      end

      it "requires year of study if role is mentee" do
        user = spec_new_deafult_user_with_year_and_role("", "Mentee")
        expect(user.errors["year_of_study"]).to include("must be selected")
      end

      it "prevents a mentor from being in 1st year" do
        user = spec_new_deafult_user_with_year_and_role("1st year", "Mentor")
        expect(user.errors["role"]).to include("can't be a mentor in 1st year")
      end

      it "prevents a mentee from being in any year other than 1st year" do
        user = spec_new_deafult_user_with_year_and_role("2nd year", "Mentee")
        expect(user.errors["role"]).to include("can only be a mentee in 1st year")
      end

      it "is a valid mentor" do
        user = spec_new_deafult_user_with_year_and_role("3rd year", "Mentor")
        expect(user.errors).to be_empty
      end

      it "is a valid mentee" do
        user = spec_new_deafult_user_with_year_and_role("1st year", "Mentee")
        expect(user.errors).to be_empty
      end
    end

    context "when a valid user is provided" do
      it "encrypts the user's private data" do
        user = spec_new_default_user

        expect(user.username).to eq("user")
        expect(user.data_crypt).not_to eq("pass")
        expect(user.errors).to be_empty
      end
    end
  end

  describe "#login" do
    context "when an invalid username is provided" do
      it "returns nil" do
        user = spec_new_default_user
        invalid_user = user.login("password" => "wrongpass")
  
        expect(invalid_user).to be_nil
      end
    end

    context "when a valid username and password is provided" do
      it "verifies login and decrypts data" do
        user = spec_new_default_user
        valid_user = user.login("password" => "pass")

        expect(user.data_crypt).not_to eq("pass")
        expect(valid_user.username).to eq("user")
        expect(valid_user.email).to eq("a@gmail.com")
      end
    end
  end
end
