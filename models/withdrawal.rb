class Withdrawal < Sequel::Model(:withdrawals)
  # Submit a withdrawal request with requester, target, role and justification
  # Returns false if the justification is empty or only whitespace
  # Otherwise, creates a new withdrawal record with status set to "pending"
  def self.submit(requester, target, role, justification)
    return false if justification.to_s.strip.empty?

    create(
      requester: requester,
      target: target,
      role: role,
      justification: justification.strip,
      status: "pending"
    )
    
    true
  end

  # Returns all withdrawal requests which are still pending, ordered by creation time
  def self.pending_requests
    where(status: "pending").order(:created_at)
  end

  # Approves a withdrawal request by ID
  # Updates the corresponding Application status to "withdrawn"
  # Deletes the corresponding Match record
  # Decrements the mentor's mentee_count if applicable
  # Sets the withdrawal status to "approved"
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
    
    # Only decrement mentee_count if it is defined and greater than zero
    if mentor && mentor.mentee_count && mentor.mentee_count > 0
      mentor.update(mentee_count: mentor.mentee_count - 1)
    end

    withdrawal.update(status: "approved")
  end
  
  # Denies a withdrawal request by ID, setting its status to "denied"
  def self.deny(id)
    withdrawal = where(id: id).first
    withdrawal.update(status: "denied") if withdrawal
  end
end
