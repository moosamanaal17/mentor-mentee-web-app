RSpec.describe Application do
  describe "#submit" do
    context "has justification param empty" do
      it "requires a justification" do
        application = Application.new
        application.submit("justification" => "")
        expect(application.justification).to be_nil
        expect(application.errors["justification"]).to include("is required")
      end
    end

    context "justification exceeds words amount" do
      it "shows a word limit error" do
        justification = Array.new(101, "word").join(" ")
        application = Application.new
        application.submit("justification" => justification)
        expect(application.justification).to be_nil
        expect(application.errors["justification"]).to include("must be 100 words or fewer")
      end
    end

    context "has a justification" do
      it "links justification param correctly" do
        application = Application.new
        application.submit("justification" => "valid")
        expect(application.justification).to include("valid")
      end
    end

    context "metor and mentee application already exists" do
      it "returns an already existing error" do
        application1 = Application.new
        application1.mentor_username = "user1"
        application1.mentee_username = "user2"
        application1.save_changes
        application2 = Application.new
        application2.submit("mentor_username" => "user1", "mentee_username" => "user2")
        expect(application2.mentor_username).to be_nil
        expect(application2.mentee_username).to be_nil
        expect(application2.errors["existing"]).to include("You have already applied to this mentor.")
      end
    end

    context "no available mentors" do
      it "includes mentor error" do
        user = spec_new_default_user
        user.verified = true
        user.mentee_count = 3
        user.save_changes
        application = Application.new
        application.submit("justification" => "valid", "mentor_username" => "user", "mentee_username" => "mentee")
        expect(application.errors["mentor"]).to include("This mentor is no longer available.")
      end

      it "returns false but saves application with a waiting status" do
        application = Application.new
        result = application.submit("justification" => "valid", "mentor_username" => "user1", "mentee_username" => "user2")
        expect(result).to be false
        expect(application.justification).to include("valid")
        expect(application.mentor_username).to include("none")
        expect(application.mentee_username).to include("user2")
        expect(application.status).to include("waiting")
        expect(application.errors["mentor"]).to include("No mentors currently available. You have been added to the waiting list.")
      end
    end

    context "available mentors and valid params" do
      it "returns true and saves application with a pending status" do
        user = spec_new_default_user
        user.verified = true
        user.save_changes
        application = Application.new
        result = application.submit("justification" => "valid", "mentor_username" => "user1", "mentee_username" => "user2")
        expect(result).to be true
        expect(application.justification).to include("valid")
        expect(application.mentor_username).to include("user1")
        expect(application.mentee_username).to include("user2")
        expect(application.status).to include("pending")
      end
    end
  end

  describe ".waiting_list" do
    context "when there are no applications in the waiting list" do
      it "is empty" do
        expect(Application.waiting_list).to be_empty
      end

      it "does not include applications with pending status created within a week" do
        application = Application.new
        application.status = "pending"
        application.created_at = Time.now
        application.save_changes
        expect(Application.waiting_list).to be_empty
      end

      it "does not include accepted applications" do
        application = Application.new
        application.status = "accepted"
        application.save_changes
        expect(Application.waiting_list).to be_empty
      end
    end

    context "when there are applications in the waiting list" do
      it "includes applications with waiting status" do
        application = Application.new
        application.status = "waiting"
        application.save_changes
        expect(Application.waiting_list).to include(application)
      end

      it "includes applications with pending status created than a week ago" do
        application = Application.new
        application.status = "pending"
        application.created_at = Time.now - 8 * 24 * 60 * 60
        application.save_changes
        expect(Application.waiting_list).to include(application)
      end
    end
  end

  describe ".unavailable_notifications" do
    context "when there are no applications for the mentee provided" do
      it "returns an empty array" do
        mentee = spec_new_default_mentee
        unavailable_mentors = Application.unavailable_notifications(mentee.username)
        expect(unavailable_mentors).to be_empty
      end
    end

    context "when the mentee application is still valid, mentor has less than 3 assigned mentees" do
      it "returns an empty array" do
        mentee = spec_new_default_mentee
        mentor = spec_new_default_user
        application = Application.new
        application.mentee_username = mentee.username
        application.mentor_username = mentor.username
        application.status = "pending"
        application.save_changes
    
        unavailable_mentors = Application.unavailable_notifications(mentee.username)
        expect(unavailable_mentors).to be_empty
      end
    end

    context "when the mentee application is not valid anymore, mentor's assigned mentees limit reached" do
      it "returns a mentor username in an array" do
        mentee = spec_new_default_mentee
        mentor = spec_new_default_user
        mentor.mentee_count = 3
        mentor.save_changes
        application = Application.new
        application.mentee_username = mentee.username
        application.mentor_username = mentor.username
        application.status = "pending"
        application.save_changes
    
        unavailable_mentors = Application.unavailable_notifications(mentee.username)
        expect(unavailable_mentors).to include(mentor.username)
      end

      it "returns an array of mentor usernames" do
        mentee = spec_new_default_mentee
        mentor1 = spec_new_default_user
        mentor1.mentee_count = 3
        mentor1.save_changes
        application1 = Application.new
        application1.mentee_username = mentee.username
        application1.mentor_username = mentor1.username
        application1.status = "pending"
        application1.save_changes
        mentor2 = spec_new_default_mentor
        mentor2.mentee_count = 3
        mentor2.save_changes
        application2 = Application.new
        application2.mentee_username = mentee.username
        application2.mentor_username = mentor2.username
        application2.status = "pending"
        application2.save_changes
    
        unavailable_mentors = Application.unavailable_notifications(mentee.username)
        expect(unavailable_mentors).to include(mentor1.username)
        expect(unavailable_mentors).to include(mentor2.username)
      end
    end
  end
end