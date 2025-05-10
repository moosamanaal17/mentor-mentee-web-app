RSpec.describe Report do
  describe ".create_report" do
    it "creates a report with correct attributes" do
      reporter = "mentee"
      reported_user = "mentor"
      role = "Mentor"
      reason = "Inappropriate behavior"
      report = Report.create_report(reporter, reported_user, role, reason)

      expect(report.reporter).to eq(reporter)
      expect(report.reported_user).to eq(reported_user)
      expect(report.role).to eq(role)
      expect(report.reason).to eq(reason)
      expect(report.created_at).not_to be_nil
    end
  end
end