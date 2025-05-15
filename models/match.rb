# The Match model maps to the :matches table.
# It represents confirmed pairings between mentors and mentees.
class Match < Sequel::Model(:matches)

  # Class method to return only active matches, defined as those created from the start of the semester.
  def self.active_only
    semester_start = Time.new(2025, 1, 20)  # Defines the start date of the semester.
    where { created_at >= semester_start }  # Filters matches created on or after the semester start.
  end

end