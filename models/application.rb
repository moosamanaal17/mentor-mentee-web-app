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
    where(status: "waiting")
  end
  
  def self.auto_move_to_waitlist
    one_week_ago = Date.today - 7
    return if User.available_mentors.empty?

    stale_apps = where(status: "pending")
      .where { created_at < one_week_ago }
      .exclude(mentor_username: "none")

    stale_apps.each do |app|
      app.update(status: "waiting", mentor_username: "none")
    end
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
    return false if Match.where(mentee_username: self.mentee_username).first

    if new_status == "accepted"
      self.status = new_status    
      self.save_changes
      Match.create(mentor_username: self.mentor_username, mentee_username: self.mentee_username)
      
      mentor = User.where(username: self.mentor_username).first
      mentor.increment_mentee_count if mentor

      # Remove all other applications from the same mentee
      Application.where(mentee_username: self.mentee_username)
                 .exclude(mentor_username: self.mentor_username).delete
    elsif new_status == "declined"
      self.status = new_status
      self.save_changes
    end
    
    true
  end

  def accept
    update_status("accepted")
  end

  def decline
    update_status("declined")
  end

  def accept_from_waiting_list
    mentor = User.where(username: self.mentor_username).first
    errors.add("mentor", "not found") unless mentor
    return false unless errors.empty?

    if mentor.mentee_count && !ValidationHelpers.mentor_available?(mentor)
      errors.add("mentor", "has reached full capacity")
    end
    return false unless errors.empty?

    errors.add("mentee", "already matched") unless self.accept

    return false unless errors.empty?
    true
  end
  
end



