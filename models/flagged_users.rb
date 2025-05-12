class FlaggedUser < Sequel::Model(:flagged_users)
  unrestrict_primary_key

  def self.flag(username:, reason:, flagged_by: "admin")
    create(username: username, reason: reason.strip, flagged_by: flagged_by, status: "flagged")
  end

  def self.unflag(username)
    where(username: username).update(status: "resolved")
  end 

  def self.flagged?(username)
    where(username: username).first
  end

  def self.all_flagged
    where(status: "flagged")
  end

end

