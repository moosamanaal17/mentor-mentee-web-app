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
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.mentee_count = 3
        mentor.save_changes
        application = Application.new
        application.submit("justification" => "valid", "mentor_username" => mentor.username, "mentee_username" => "mentee")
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
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        application = Application.new
        result = application.submit("justification" => "valid", "mentor_username" => mentor.username, "mentee_username" => "mentee")
        expect(result).to be true
        expect(application.justification).to include("valid")
        expect(application.mentor_username).to include(mentor.username)
        expect(application.mentee_username).to include("mentee")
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

      it "does not include pending applications with mentor_username 'none'" do
        application = Application.new
        application.status = "pending"
        application.created_at = Time.now - 8 * 24 * 60 * 60
        application.mentor_username = "none"
        application.save_changes
      
        expect(Application.waiting_list).not_to include(application)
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
        application.mentor_username = "mentor1"
        application.save_changes
        expect(Application.waiting_list).to include(application)
      end
    end
  end

  describe ".unavailable_notifications" do
    context "when there are no applications for the mentee provided" do
      it "returns an empty array" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        unavailable_mentors = Application.unavailable_notifications(mentee.username)
        expect(unavailable_mentors).to be_empty
      end
    end

    context "when the mentee application is still valid, mentor has less than 3 assigned mentees" do
      it "returns an empty array" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
    
        unavailable_mentors = Application.unavailable_notifications(mentee.username)
        expect(unavailable_mentors).to be_empty
      end
    end

    context "when the mentee application is not valid anymore, mentor's assigned mentees limit reached" do
      it "returns a mentor username in an array" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        mentor.mentee_count = 3
        mentor.save_changes
    
        unavailable_mentors = Application.unavailable_notifications(mentee.username)
        expect(unavailable_mentors).to include(mentor.username)
      end

      it "returns an array of mentor usernames" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")

        application1 = spec_new_default_application_with_mentor_and_mentee(mentor1, mentee)
        application2 = spec_new_default_application_with_mentor_and_mentee(mentor2, mentee)
                          
        mentor1.mentee_count = 3
        mentor1.save_changes
        mentor2.mentee_count = 3
        mentor2.save_changes

        unavailable_mentors = Application.unavailable_notifications(mentee.username)
        expect(unavailable_mentors).to include(mentor1.username)
        expect(unavailable_mentors).to include(mentor2.username)
      end
    end
  end

  describe "#update_status" do
    context "when a match for the mentee already exists" do
      it "does not update the application and does not create a new match" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)

        match = Match.new
        match.mentee_username = mentee.username
        # mentor_username cant be empty on match
        match.mentor_username = "any_mentor"
        match.save_changes
  
        application.update_status("accepted")
  
        expect(application.status).to eq("pending")
        expect(Match.where(mentor_username: mentor.username, mentee_username: mentee.username)).to be_empty
      end
    end 

    context "when the application is accepted" do
      it "updates the application status, creates a match and incrementes mentors mentee count" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
    
        application.update_status("accepted")
    
        expect(application.status).to eq("accepted")
        expect(Match.where(mentee_username: mentee.username, mentor_username: mentor.username)).not_to be_empty
        expect(User.where(username: mentor.username).first.mentee_count).to eq(1)
      end

      it "deletes all other mentee applications except for the accepted mentor" do
        mentor1 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor2 = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
    
        application1 = spec_new_default_application_with_mentor_and_mentee(mentor1, mentee)
        application2 = spec_new_default_application_with_mentor_and_mentee(mentor2, mentee)
    
        application1.update_status("accepted")
    
        expect(application1.status).to eq("accepted")
        expect(Application.where(id: application1.id)).not_to be_empty
        expect(Application.where(mentee_username: mentee.username, mentor_username: mentor2.username)).to be_empty 
      end
    end

    context "when the application is declined" do
      it "updates the application status to decline" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        application.update_status("declined")
    
        expect(application.status).to eq("declined")
        expect(Application.where(id: application.id)).not_to be_empty
      end
    end
  end

  describe "#accept" do
    context "when there is no match for the same mentee in the application" do
      it "updates the status to accepted and creates a match" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        application.accept

        expect(application.status).to eq("accepted")
        expect(Match.where(mentee_username: mentee.username, mentor_username: mentor.username)).not_to be_empty
        expect(User.where(username: mentor.username).first.mentee_count).to eq(1)
      end
    end
  end

  describe "#decline" do
    context "when there is no match for the same mentee in the application" do
      it "updates the status to declined" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        application.decline

        expect(application.status).to eq("declined")
        expect(Match.where(mentee_username: mentee.username, mentor_username: mentor.username)).to be_empty
      end
    end
  end

  describe "#accept_from_waiting_list" do
    context "when mentor user is not on db anymore" do
      it "returns false and a mentor error" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        mentor.delete
        success = application.accept_from_waiting_list

        expect(success).to be false
        expect(application.errors["mentor"]).to include("not found")
      end
    end

    context "when mentor's mentee capacity is full" do
      it "returns false and a mentor error" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        mentor.mentee_count = mentor.mentee_capacity
        mentor.save_changes
        success = application.accept_from_waiting_list

        expect(success).to be false
        expect(application.errors["mentor"]).to include("has reached full capacity")
      end
    end

    context "when mentor and mentee has already been matched" do
      it "returns false and a mentee error" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        match = Match.new
        match.mentor_username = mentor.username
        match.mentee_username = mentee.username
        match.save_changes
        success = application.accept_from_waiting_list

        expect(success).to be false
        expect(application.errors["mentee"]).to include("already matched")
      end
    end

    context "when mentor on waiting_list application has been accepted successfully" do
      it "returns true, saves application changes and creates a match" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        success = application.accept_from_waiting_list
        match = Match.where(mentor_username: mentor.username, mentee_username: mentee.username).first
        mentor = User.where(username: mentor.username).first

        expect(success).to be true
        expect(application.status).to eq("accepted")
        expect(mentor.mentee_count).to eq(1)
        expect(match.mentor_username).to eq(mentor.username)
        expect(match.mentee_username).to eq(mentee.username)
      end
    end
  end
end