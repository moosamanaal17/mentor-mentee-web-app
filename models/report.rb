# The Report model maps to the :reports table.
# It handles user reports, typically submitted when one user flags another for inappropriate behaviour or issues.

class Report < Sequel::Model(:reports)

  # Class method to create a report, ensuring the reason is not empty.
  # Returns false if the reason is blank, otherwise creates and saves the report.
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

  # Class method to retrieve all reports, grouped by the reported user.
  # Useful for administrative review of multiple reports against the same individual.
  def self.pending_reports
    all.group_by(&:reported_user)
  end
  
end
