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
    if mentor && (mentor.mentee_count || 0) >= 3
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
    Application.where(status: "waiting").or(
      status: "pending", created_at: ..one_week_ago
    )
  end
  
  def self.unavailable_notifications(mentee_username)
    full_mentor_usernames = []
    applications = where(mentee_username: mentee_username, status: "pending").all
  
    applications.each do |application|
      mentor = User.where(username: application.mentor_username).first
      if mentor && mentor.mentee_count.to_i >= 3
        full_mentor_usernames << mentor.username
      end
    end
  
    full_mentor_usernames
  end

  def self.update_status(mentee, mentor, new_status)
    app = Application.where(mentee_username: mentee, mentor_username: mentor).first
    return unless app
    
    return if Match.where(mentee_username: mentee).first

    if new_status == "accepted"
      app.update(status: new_status)
      Match.create(mentor_username: mentor, mentee_username: mentee)
      User.increment_mentee_count(mentor)
      
      #remove other applications for the same mentee
      Application.where(mentee_username: mentee).exclude(mentor_username: mentor).delete
    elsif new_status == "declined"
      app.update(status: new_status)
    end
  end

  def self.accept(mentor_username, mentee_username)
    update_status(mentee_username, mentor_username, "accepted")
  end
  
  def self.decline(mentor_username, mentee_username)
    update_status(mentee_username, mentor_username, "declined")
  end
end

