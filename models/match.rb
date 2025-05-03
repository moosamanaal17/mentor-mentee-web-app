class Match < Sequel::Model(:matches)
  def self.active_only
    semester_start = Time.new(2025, 1, 20)
    where { created_at >= semester_start }
  end
end
