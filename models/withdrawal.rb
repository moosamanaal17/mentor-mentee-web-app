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

    if withdrawal.role == "Mentor"
      mentor_username = withdrawal.requester
      mentee_username = withdrawal.target
    else
      mentor_username = withdrawal.target
      mentee_username = withdrawal.requester
    end

    Application.where(
      mentor_username: mentor_username,
      mentee_username: mentee_username
    ).update(status: "withdrawn")

    Match.where(
      mentor_username: mentor_username,
      mentee_username: mentee_username
    ).delete

    mentor = User.where(username: mentor_username).first
    
    if mentor && mentor.mentee_count && mentor.mentee_count > 0
      mentor.update(mentee_count: mentor.mentee_count - 1)
    end

    withdrawal.update(status: "approved")
  end
  
  def self.deny(id)
    withdrawal = where(id: id).first
    withdrawal.update(status: "denied") if withdrawal
  end
end