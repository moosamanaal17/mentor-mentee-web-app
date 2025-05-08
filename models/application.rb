class Application < Sequel::Model
  include Validation

  def submit(params)  
    justification = params.fetch("justification", "").strip
    errors.add("justification", "is required") if justification.empty?
    errors.add("justification", "must be 100 words or fewer") if justification.split.size > 100

    mentor_username = params.fetch("mentor_username", "").strip
    mentee_username = params.fetch("mentee_username", "").strip
  
    if Application.where(mentee_username: mentee_username, mentor_username: mentor_username).first
      errors.add("existing", "You have already applied to this mentor.")
    end
  
    mentor = User.where(username: mentor_username, role: "Mentor", verified: true).first
    if mentor && !ValidationHelpers.mentor_available?(mentor)
      errors.add("mentor", "This mentor is no longer available.")
    end
  
    return false unless errors.empty?
  
    self.mentee_username = mentee_username
    self.justification = justification
    self.created_at = Time.now
  
    if User.available_mentors.empty?
      self.mentor_username = "none"
      self.status = "waiting"
      save
      errors.add("mentor", "No mentors currently available. You have been added to the waiting list.")
      return false
    end 
  
    self.mentor_username = mentor_username
    self.status = "pending"
    save
  
    true
  end

  def self.waiting_list 
    one_week_ago = Time.now - 7 * 24 * 60 * 60
    
    stale_applications = where(status: "pending")
            .where { created_at < one_week_ago }
            .exclude(mentor_username: "none")
    
    direct_waitlist = where(status: "waiting")

    stale_applications.union(direct_waitlist)
  end
  
  def self.unavailable_notifications(mentee_username)
    full_mentor_usernames = []
    applications = where(mentee_username: mentee_username, status: "pending").all
  
    applications.each do |application|
      mentor = User.where(username: application.mentor_username).first
      if mentor && !ValidationHelpers.mentor_available?(mentor)
        full_mentor_usernames << mentor.username
      end
    end
  
    full_mentor_usernames
  end

  def update_status(new_status)
    return if Match.where(mentee_username: self.mentee_username).first

    if new_status == "accepted"
      self.update(status: new_status)
      Match.create(mentor_username: self.mentor_username, mentee_username: self.mentee_username)
      
      mentor = User.where(username: self.mentor_username).first
      mentor.increment_mentee_count if mentor

      # Remove all other applications from the same mentee
      Application.where(mentee_username: self.mentee_username)
                 .exclude(mentor_username: self.mentor_username).delete
    elsif new_status == "declined"
      self.update(status: new_status)
    end
  end

  def accept
    update_status("accepted")
  end

  def decline
    update_status("declined")
  end

  def self.accept_from_waiting_list(mentor_username, mentee_username)
    return { success: false, error: "Mentor username missing" } if mentor_username.nil?
    return { success: false, error: "Mentee username missing" } if mentee_username.nil?

    mentor = User.where(username: mentor_username).first
    return { success: false, error: "Mentor not found" } unless mentor

    if mentor.mentee_count && !ValidationHelpers.mentor_available?(mentor)
      return { success: false, error: "Mentor has reached full capacity" }
    end

    existing_match = Match.where(mentee_username: mentee_username).first
    return { success: false, error: "Mnetee is already matched" } if existing_match

    application = where(mentee_username: mentee_username).where { (status =~ "pending") | (status=~ "waiting") }.first

    return {success: false, error:"No valid applications found" } unless application

    application.update(status: "accepted", mentor_username: mentor_username)

    Match.create(
      mentor_username: mentor_username,
      mentee_username: mentee_username,
      created_at: Time.now
    )

    mentor = User.where(username: mentor_username).first
    mentor.increment_mentee_count if mentor

    { success: true }
  end
end



