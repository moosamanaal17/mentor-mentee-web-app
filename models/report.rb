class Report < Sequel::Model(:reports)
  def self.create_report(reporter, reported_user, role, reason)
    return false if reason.to_s.strip.empty?

    Report.create(
      reporter: reporter,
      reported_user: reported_user.to_s.strip,
      role: role,
      reason: reason,
      created_at: Time.now
    )
  end

  def self.pending_reports
    all.group_by(&:reported_user)
  end
  
end  