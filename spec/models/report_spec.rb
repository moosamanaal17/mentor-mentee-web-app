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

  describe ".pending_reports" do
    context "when there are multiple reports for different users" do
      it "groups the reports by reported_user" do
        mentee = spec_new_default_user_with_year_and_role("1st year", "Mentee")
        mentor = spec_new_default_user_with_year_and_role("2nd year", "Mentor")
        reporter = spec_new_default_user_with_year_and_role("3rd year", "Mentee")
  
        Report.create(reported_user: mentee.username, reporter: reporter.username, reason: "Spam")
        Report.create(reported_user: mentee.username, reporter: reporter.username, reason: "Offensive language")
        Report.create(reported_user: mentor.username, reporter: reporter.username, reason: "Inappropriate content")
        reports = Report.pending_reports
  
        expect(reports.keys).to include(mentee.username, mentor.username)
        expect(reports[mentee.username].size).to eq(2)
        expect(reports[mentor.username].size).to eq(1)
      end
    end
  
    context "when there are no reports" do
      it "returns empty hash" do
        result = Report.pending_reports
        expect(result).to be_empty
      end
    end
  end
end