class Report < Sequel::Model(:reports)
  def self.create_report(reporter, reported_user, role, reason)
    Report.create(
      reporter: reporter,
      reported_user: reported_user,
      role: role,
      reason: reason
    )
  end
end  