RSpec.describe FlaggedUser do
  describe ".flag" do
    context "when given valid parameters" do
      it "creates a flagged user with correct details" do
        username = "testuser1"
        reason = "Spam content"
        flagged_by = "moderator"
        flagged_user = FlaggedUser.flag(username: username, reason: reason, flagged_by: flagged_by)

        expect(flagged_user.username).to eq(username)
        expect(flagged_user.reason).to eq(reason.strip)
        expect(flagged_user.status).to eq("flagged")
        expect(flagged_user.flagged_by).to eq(flagged_by)
      end
    end
  end

  describe ".unflag" do
    context "when the user is flagged" do
      it "updates the status to resolved" do
        username = "flagged_user1"
        FlaggedUser.flag(username: username, reason: "Test violation")
        expect(FlaggedUser.flagged?(username).status).to eq("flagged")
        FlaggedUser.unflag(username)

        updated_user = FlaggedUser.flagged?(username)
        expect(updated_user.status).to eq("resolved")
      end
    end

    context "when the user is not found" do
      it "does not create a new record" do
        FlaggedUser.unflag("ghost_user")
        expect(FlaggedUser.flagged?("ghost_user")).to be_nil
      end
    end
  end

  describe ".flagged?" do
    context "when the user is flagged" do
      it "returns the flagged user record" do
        username = "flagged_user1"
        FlaggedUser.flag(username: username, reason: "Test reason")
        flagged = FlaggedUser.flagged?(username)

        expect(flagged).not_to be_nil
        expect(flagged.username).to eq(username)
        expect(flagged.status).to eq("flagged")
      end
    end

    context "when the user is not flagged" do
      it "returns nil" do
        result = FlaggedUser.flagged?("nonexistent_user")
        expect(result).to be_nil
      end
    end
  end

  describe ".all_flagged" do
    context "when there are flagged users" do
      it "returns all users with status 'flagged'" do
        FlaggedUser.flag(username: "user1", reason: "reason1")
        FlaggedUser.flag(username: "user2", reason: "reason2")
        FlaggedUser.flag(username: "user3", reason: "reason3")
        FlaggedUser.unflag("user2")  # user2 should now be excluded

        flagged_users = FlaggedUser.all_flagged.all

        usernames = flagged_users.map(&:username)
        expect(usernames).to include("user1", "user3")
        expect(usernames).not_to include("user2")
      end
    end

    context "when there are no flagged users" do
      it "returns an empty dataset" do
        result = FlaggedUser.all_flagged.all
        expect(result).to be_empty
      end
    end
  end
end