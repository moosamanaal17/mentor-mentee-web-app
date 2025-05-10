RSpec.describe Withdrawal do
  describe ".submit" do
    context "when justification is empty or invalid" do
      it "returns false and does not create a record" do
        success = Withdrawal.submit("mentor", "mentee", "Mentor", "")
        expect(success).to be false
        expect(Withdrawal.where(requester: "mentor").first).to be_nil
      end
    end

    context "when justification is valid" do
      it "returns true, creates a withdrawal request with params and sets status to pending" do
        success = Withdrawal.submit("mentor", "mentee", "Mentor", "justification")
        withdrawal = Withdrawal.where(requester: "mentor").first

        expect(success).to be true
        expect(withdrawal.requester).to eq("mentor")
        expect(withdrawal.target).to eq("mentee")
        expect(withdrawal.role).to eq("Mentor")
        expect(withdrawal.justification).to eq("justification")
        expect(withdrawal.status).to eq("pending")
      end
    end
  end

  describe ".pending_requests" do
    it "returns withdrawals with pending status and orders them by time created" do
      withdrawal1 = Withdrawal.create(requester: "mentor1", target: "mentee1", role: "Mentor",
        justification: "justification", status: "pending", created_at: Time.now)

      withdrawal2 = Withdrawal.create(requester: "mentor2", target: "mentee2", role: "Mentor",
        justification: "justification", status: "approved", created_at: Time.now - 1 * 60)

      withdrawal3 = Withdrawal.create(requester: "mentor3", target: "mentee3", role: "Mentor",
        justification: "justification", status: "pending", created_at: Time.now - 2 * 60)

      result = Withdrawal.pending_requests.all

      expect(result).to eq([withdrawal3, withdrawal1])
      expect(result).not_to include(withdrawal2)
    end
  end

  describe ".approve" do
    context "when withdrawl with id selected does not exist" do
      it "returns nothing" do
        Withdrawal.approve(1)
        withdrawal = Withdrawal.where(id: 1).first
        expect(withdrawal). to be_nil
      end
    end

    context "when withdrawal exists and withdrawal role is Mentor" do
      it "updates application and withdrawal statuses, deletes match and decreases mentor's mentee_count" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.mentee_count = 2
        mentor.save_changes
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        match = Match.create(mentor_username: mentor.username, mentee_username: mentee.username)

        withdrawal = Withdrawal.create(requester: mentor.username, target: mentee.username, role: "Mentor",
          justification: "justification", status: "pending", created_at: Time.now)
        Withdrawal.approve(withdrawal.id)

        mentor = User.where(username: mentor.username).first
        application = Application.where(id: application.id).first
        match = Match.where(id: match.id).first
        withdrawal = Withdrawal.where(id: withdrawal.id).first
  
        expect(application.status).to eq("withdrawn")
        expect(match).to be_nil
        expect(mentor.mentee_count).to eq(1)
        expect(withdrawal.status).to eq("approved")
      end
  
      it "does not decrease mentee_count below 0 and does not affect application and matches that do not exist" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
  
        withdrawal = Withdrawal.create(requester: mentor.username, target: mentee.username, role: "Mentor",
          justification: "justification", status: "pending", created_at: Time.now)
        Withdrawal.approve(withdrawal.id)

        mentor = User.where(username: mentor.username).first
        withdrawal = Withdrawal.where(id: withdrawal.id).first

        expect(mentor.mentee_count).to eq(0)
        expect(withdrawal.status).to eq("approved")
      end
    end

    context "when withdrawal exists and withdrawal role is Mentee" do
      it "updates application and withdrawal statuses, deletes match and decreases mentor's mentee_count" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentor.mentee_count = 1
        mentor.save_changes
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        application = spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
        match = Match.create(mentor_username: mentor.username, mentee_username: mentee.username)
    
        withdrawal = Withdrawal.create(requester: mentee.username, target: mentor.username, role: "Mentee",
          justification: "good reason", status: "pending", created_at: Time.now)
        Withdrawal.approve(withdrawal.id)
    
        mentor = User.where(username: mentor.username).first
        application = Application.where(id: application.id).first
        match = Match.where(id: match.id).first
        withdrawal = Withdrawal.where(id: withdrawal.id).first
    
        expect(application.status).to eq("withdrawn")
        expect(match).to be_nil
        expect(mentor.mentee_count).to eq(0)
        expect(withdrawal.status).to eq("approved")
      end
    
      it "does not decrease mentee_count below 0 if it is already 0" do
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
    
        withdrawal = Withdrawal.create(requester: mentee.username, target: mentor.username, role: "Mentee",
          justification: "not needed anymore", status: "pending")
        Withdrawal.approve(withdrawal.id)
    
        mentor.refresh
        withdrawal.refresh
    
        expect(mentor.mentee_count).to eq(0)
        expect(withdrawal.status).to eq("approved")
      end
    end
  end

  describe ".deny" do
    context "when withdrawl with id selected does not exist" do
      it "returns nothing" do
        Withdrawal.deny(1)
        withdrawal = Withdrawal.where(id: 1).first
        expect(withdrawal). to be_nil
      end
    end
  
    context "when withdrawal with given id exists" do
      it "updates the withdrawal status to denied" do
        withdrawal = Withdrawal.create(requester: "mentor", target: "mentee", role: "Mentor",
          justification: "justification", status: "pending")
  
        Withdrawal.deny(withdrawal.id)
        withdrawal = Withdrawal.where(id: withdrawal.id).first
  
        expect(withdrawal.status).to eq("denied")
      end
    end
  end
end