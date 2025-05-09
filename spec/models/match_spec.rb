RSpec.describe Match do
  describe ".active_only" do
    context "when there are inactive matches" do
      it "does not return the matches" do
        match1 = Match.create(mentor_username: "mentor1", mentee_username: "mentee1", created_at: Time.new(2024, 12, 1))
        match2 = Match.create(mentor_username: "mentor2", mentee_username: "mentee2", created_at: Time.new(2024, 1, 21))
        active_matches = Match.active_only

        expect(active_matches).not_to include(match1)
        expect(active_matches).not_to include(match2)
      end
    end

    context "when there are no active matches" do
      it "returns array with active matches" do
        match1 = Match.create(mentor_username: "mentor1", mentee_username: "mentee1", created_at: Time.new(2025, 2, 21))
        match2 = Match.create(mentor_username: "mentor1", mentee_username: "mentee1", created_at: Time.new(2026, 1, 19))
        active_matches = Match.active_only

        expect(active_matches).to include(match1)
        expect(active_matches).to include(match2)
      end
    end
  end
end