class Match < Sequel::Model(:matches)
  def self.active_only
    semester_end = Time.new(2025, 6, 30)
    where { created_at >= semester_end - (180 * 24 * 60 * 60) }
  end
end
