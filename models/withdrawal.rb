class Withdrawal < Sequel::Model(:withdrawals)
  def self.submit(requester, target, role, justification)
    return { success: false, error: "Justification required." } if justification.to_s.strip.empty?

    create(
      requester: requester,
      target: target,
      role: role,
      justification: justification.strip,
      status: "pending"
    )
    { success: true}
  end

  def self.pending_requests
    where(status: "pending").order(:created_at)
  end

  def self.approve(id)
    withdrawal = where(id: id).first
    return unless withdrawal

    Match.where(mentor_username: withdrawal.role == "Mentor" ? withdrawal.requester : withdrawal.target,
                mentee_username: withdrawal.role == "Mentor" ? withdrawal.target : withdrawal.requester).delete

    mentor_username = withdrawal.role == "Mentor" ? withdrawal.requester : withdrawal.target
    User.where(username: mentor_username).update(mentee_count: Sequel.lit("mentee_count - 1"))
    
    withdrawal.update(status: "approved")
  end
  
  def self.deny(id)
    withdrawal = where(id: id).first
    withdrawal.update(status: "denied") if withdrawal
  end
end