# The FlaggedUser model maps to the :flagged_users table.
# It represents users who have been flagged for review or disciplinary action.
class FlaggedUser < Sequel::Model(:flagged_users)
  # Allows manual setting of the primary key, which may be useful for admin-level operations.
  unrestrict_primary_key

  # Class method to flag a user with a given reason and the username of the flagger (defaults to "admin").
  def self.flag(username:, reason:, flagged_by: "admin")
    create(username: username, reason: reason.strip, flagged_by: flagged_by, status: "flagged")
  end

  # Class method to mark a flagged user as resolved (i.e., unflag them).
  def self.unflag(username)
    where(username: username).update(status: "resolved")
  end 

  # Class method to check if a user is currently flagged.
  def self.flagged?(username)
    where(username: username).first
  end

  # Class method to return all users who are currently flagged.
  def self.all_flagged
    where(status: "flagged")
  end

end
