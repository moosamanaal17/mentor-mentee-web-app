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
        mentor = spec_new_default_user_with_year_and_role("", "Mentor")
        expect(mentor.errors["year_of_study"]).to include("must be selected")
      end

      it "requires year of study if role is mentee" do
        mentee = spec_new_default_user_with_year_and_role("", "Mentee")
        expect(mentee.errors["year_of_study"]).to include("must be selected")
      end

      it "prevents a mentor from being in 1st year" do
        mentor = spec_new_default_user_with_year_and_role("1st year", "Mentor")
        expect(mentor.errors["role"]).to include("can't be a mentor in 1st year")
      end

      it "prevents a mentee from being in any year other than 1st year" do
        mentee = spec_new_default_user_with_year_and_role("2nd year", "Mentee")
        expect(mentee.errors["role"]).to include("can only be a mentee in 1st year")
      end
    end

    context "when role is mentor and there is no settings establisehd" do
      it "sets the mentee capacity to 3" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        expect(mentor.mentee_capacity). to eq(3)
      end
    end

    context "when role is mentor and there are settings establisehd" do
      it "sets the mentee capacity to the settings default capacity" do
        Setting.set("default_mentee_capacity", 6)
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        expect(mentor.mentee_capacity). to eq(6)
      end
    end

    context "when a valid user is provided" do
      it "is a valid mentor" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        expect(mentor.errors).to be_empty
      end

      it "is a valid mentee" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        expect(mentee.errors).to be_empty
      end

      it "encrypts the user's private data" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")

        expect(mentee.username).to eq("mentee")
        expect(mentee.data_crypt).not_to eq("pass")
        expect(mentee.errors).to be_empty
      end
    end
  end

  describe "#increment_mentee_count" do
    context "when a mentor was just created" do
      it "increments mentee_count by 1 from the deafult value of 0" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.increment_mentee_count
        expect(mentor.mentee_count).to eq(1)
      end
    end

    context "when a mentor already had mentees" do
      it "increments mentee_count by 1" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.mentee_count = 2
        mentor.save_changes
        mentor.increment_mentee_count
        expect(mentor.mentee_count).to eq(3)
      end
    end
  end

  describe ".available_mentors" do
    context "there are no available mentors" do
      it "returns and empty array" do
        expect(User.available_mentors).to be_empty
      end

      it "does not return user that are not mentors" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        expect(User.available_mentors).to be_empty
      end

      it "does not return unverified mentors" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.verified = false
        mentor.save_changes
        expect(User.available_mentors).to be_empty
      end

      it "does not return mentors with more or equal than the max mentees" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.mentee_count = 3
        mentor.save_changes
        expect(User.available_mentors).to be_empty
      end
    end

    context "there are available mentors" do
      it "returns a mentor" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        expect(User.available_mentors).to include(mentor)
      end

      it "returns multiple mentors" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        expect(User.available_mentors).to include(mentor1)
        expect(User.available_mentors).to include(mentor2)
      end
    end
  end

  describe "#login" do
    context "when an invalid username is provided" do
      it "returns nil" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        invalid_user = mentee.login("password" => "wrongpass")
  
        expect(invalid_user).to be_nil
      end
    end

    context "when a valid username and password is provided" do
      it "verifies login and decrypts data" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        valid_user = mentee.login("password" => "pass")

        expect(mentee.data_crypt).not_to eq("pass")
        expect(valid_user.username).to eq(mentee.username)
        expect(valid_user.email).to eq(mentee.email)
      end
    end
  end

  describe "#verify" do
    context "when the user is not verified" do
      it "sets verified to true" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentee.verified = false
        mentee.save_changes
        mentee.verify
        expect(mentee.verified).to be(true)
      end
    end

    context "when the user is already verified" do
      it "keeps verified as true" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.verify
        expect(mentor.verified).to be(true)
      end
    end
  end
  
  describe "#create_admin" do
    context "with empty params" do
      it "fails if email is empty" do
        admin = User.new
        success = admin.create_admin("email" => "", "password" => "pass", "confirm_password" => "pass")
        expect(success).to be false
        expect(admin.errors["email"]).to include("cannot be empty")
      end

      it "fails if password is empty" do
        admin = User.new
        success = admin.create_admin("email" => "a@gmail.com", "password" => "", "confirm_password" => "pass")
        expect(success).to be false
        expect(admin.errors["password"]).to include("cannot be empty")
      end
    end

    context "with invalid params" do
      it "fails if email is invalid" do
        admin = User.new
        success = admin.create_admin("email" => "invalid_email", "password" => "pass",
                                      "confirm_password" => "pass")
        expect(success).to be false
        expect(admin.errors["email"]).to include("not valid")
      end

      it "fails if passwords do not match" do
        admin = User.new
        success = admin.create_admin("email" => "a@gmail.com", "password" => "pass",
                                      "confirm_password" => "not_pass")
        expect(success).to be false
        expect(admin.errors["password"]).to include("doesn't match")
      end
    end

    context "with valid params" do
      it "creates a verified admin" do
        admin = User.new
        success = admin.create_admin("email" => "admin@gmail.com", "password" => "pass",
                                      "confirm_password" => "pass")

        expect(success).to be true
        expect(admin.username).to eq("admin")
        expect(admin.email).to eq("admin@gmail.com")
        expect(admin.role).to eq("Admin")
        expect(admin.verified).to be true
        expect(User.first(username: admin.username)).not_to be_nil
      end

      it "creates an admin with a unique username" do
        admin1 = spec_new_default_user_with_year_and_role("", "Admin")
        admin2 = User.new
        success = admin2.create_admin("email" => "admin1@gmail.com", "password" => "pass",
                                      "confirm_password" => "pass")

        expect(success).to be true
        expect(admin2.username).not_to eq(admin1.username)
        expect(admin1.username).to eq("admin")
        expect(admin2.username).to eq("admin1")
        expect(User.first(username: admin2.username)).not_to be_nil
      end

      it "creates different usernames for similar emails" do
        admin1 = User.new
        admin1.create_admin("email" => "admin@gmail.com", "password" => "pass", "confirm_password" => "pass")
    
        admin2 = User.new
        success = admin2.create_admin("email" => "admin_test@gmail.com", "password" => "pass",
                                      "confirm_password" => "pass")
    
        expect(success).to be true
        expect(admin2.username).not_to eq(admin1.username)
        expect(admin2.email).to eq("admin_test@gmail.com")
      end
    end
  end

  describe "#update_profile" do
    context "with invalid file type on filename" do
      it "return false and a filename error" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        success = mentor.update_profile("profile_pic" => { filename: "invalid_file.txt" })
        expect(success).to be false
        expect(mentor.errors["filename"]).to include("is an invalid file type")
      end
    end

    context "when profile excess file size" do
      it "return false and a tempfile error" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        tempfile = Tempfile.new(["test", ".jpg"])
        tempfile.write("A" * (6 * 1024 * 1024))
        tempfile.rewind
        success = mentor.update_profile("profile_pic" => { tempfile: tempfile, filename: "profile.jpg" })

        expect(success).to be false
        expect(mentor.errors["tempfile"]).to include("size too large (max 5MB)")
        tempfile.close
        tempfile.unlink
      end
    end

    context "when profile picture params are valid" do
      it "saves the picture's name on the user's db" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        tempfile = Tempfile.new(["test", ".jpg"])
        tempfile.write("A" * (1024 * 1024))
        tempfile.rewind
        success = mentor.update_profile("profile_pic" => { tempfile: tempfile, filename: "profile.jpg" })

        expect(success).to be false
        expect(mentor.profile_pic).to eq("/profile_pics/#{mentor.username}_profile.jpg")
        tempfile.close
        tempfile.unlink
      end
    end

    context "when mentor and profile picture params are valid" do
      it "returns false and saves the picture's name on the user's db" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        tempfile = Tempfile.new(["test", ".jpg"])
        tempfile.write("A" * (1024 * 1024))
        tempfile.rewind
        success = mentor.update_profile("profile_pic" => { tempfile: tempfile, filename: "profile.jpg" })

        expect(success).to be false
        expect(mentor.profile_pic).to eq("/profile_pics/#{mentor.username}_profile.jpg")
        tempfile.close
        tempfile.unlink
      end
    end

    context "when mentee and profile picture params are valid" do
      it "returns true and saves the picture's name on the user's db" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        tempfile = Tempfile.new(["test", ".jpg"])
        tempfile.write("A" * (1024 * 1024))
        tempfile.rewind
        success = mentee.update_profile("profile_pic" => { tempfile: tempfile, filename: "profile.jpg" })

        expect(success).to be true
        expect(mentee.profile_pic).to eq("/profile_pics/#{mentee.username}_profile.jpg")
        tempfile.close
        tempfile.unlink
      end
    end

    context "when mentor and mentee capacity param is less than 1" do
      it "returns false and adds a mentee_capacity error" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        success = mentor.update_profile("mentee_capacity" => "0")
        expect(success).to be false
        expect(mentor.errors["mentee_capacity"]).to include("must be a positive number")
        expect(mentor.mentee_capacity).to eq(3)
      end
    end

    context "when mentor and mentee capacity param is valid" do
      it "returns true and saves mentor's mentee_capacity" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        success = mentor.update_profile("mentee_capacity" => "8")
        expect(success).to be true
        expect(mentor.mentee_capacity).to eq(8)
      end
    end

    context "users change background or goals" do
      it "saves changes" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        success = mentee.update_profile("background" => "background", "goals" => "goals")
        expect(success).to be true
        expect(mentee.background).to include("background")
        expect(mentee.goals).to include("goals")
      end
    end
  end

  describe "#increment_flag_count" do
    context "whether flag count already has a value or not" do
      it "increments flag_count by 1" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentee.flag_count = 2
        mentee.save_changes
        mentee.increment_flag_count
        expect(mentee.flag_count).to eq(3)
      end
    end
  end

  describe "#archive!" do
    context "when called on a user" do
      it "creates an ArchivedUser with correct details" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        deleted_by = "admin"
        reason = "Violation of rules"
        mentee.archive!(deleted_by: deleted_by, reason: reason)
        archived = ArchivedUser.where(username: mentee.username).first

        expect(archived.username).to eq(mentee.username)
        expect(archived.email).to eq(mentee.email)
        expect(archived.role).to eq(mentee.role)
        expect(archived.deleted_by).to eq(deleted_by)
        expect(archived.reason).to eq(reason)
      end
    end
  end
end
