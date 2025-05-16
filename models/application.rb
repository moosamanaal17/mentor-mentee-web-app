# The Application model represents mentorship applications between mentees and mentors.
# It includes validations, submission handling, and helper methods for application state management.
class Application < Sequel::Model
  include Validation

  # Handles the submission of an application.
  def submit(params)

    assign_and_validate(params)
    # If any errors occurred, stop submission
    return false unless errors.empty?

    # Assign attributes to the application
    self.mentee_username = mentee_username
    self.justification = justification
    self.created_at = Time.now

    # If no mentors are available, add the application to a waiting list
    if User.available_mentors.empty?
      self.mentor_username = "none"
      self.status = "waiting"
      save
      errors.add("mentor", "No mentors currently available. You have been added to the waiting list.")
      return false
    end

    # Otherwise, assign the selected mentor and set status to pending
    self.mentor_username = mentor_username
    self.status = "pending"
    save

    true
  end

  def assign_and_validate(params)
    # Get and sanitize justification input
    justification = params.fetch("justification", "").strip
    errors.add("justification", "is required") if justification.empty?
    errors.add("justification", "must be 100 words or fewer") if justification.split.size > 100

    # Get mentor and mentee usernames
    mentor_username = params.fetch("mentor_username", "").strip
    mentee_username = params.fetch("mentee_username", "").strip

    # Prevent duplicate applications
    if Application.where(mentee_username: mentee_username, mentor_username: mentor_username).first
      errors.add("existing", "You have already applied to this mentor.")
    end

    # Check mentor availability
    mentor = User.where(username: mentor_username, role: "Mentor", verified: true).first
    if mentor && !ValidationHelpers.mentor_available?(mentor)
      errors.add("mentor", "This mentor is no longer available.")
    end
  end

  # Returns all applications that are currently on the waiting list
  def self.waiting_list 
    where(status: "waiting")
  end

  # Moves stale applications (older than 7 days) to the waiting list
  def self.auto_move_to_waitlist
    one_week_ago = Date.today - 7
    return if User.available_mentors.empty?

    # Find applications older than 7 days that are still pending
    stale_apps = where(status: "pending")
      .where { created_at < one_week_ago }
      .exclude(mentor_username: "none")

    # Move each stale application to waiting list
    stale_apps.each do |app|
      app.update(status: "waiting", mentor_username: "none")
    end
  end

  # Returns a list of mentors a mentee has applied to but are now unavailable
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

  # Updates the status of an application, and creates a Match if accepted
  def update_status(new_status)
    return false if Match.where(mentee_username: self.mentee_username).first

    if new_status == "accepted"
      self.status = new_status    
      self.save_changes
      Match.create(mentor_username: self.mentor_username, mentee_username: self.mentee_username)
      
      # Increment mentor's mentee count if applicable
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

  # Shorthand for accepting an application
  def accept
    update_status("accepted")
  end

  # Shorthand for declining an application
  def decline
    update_status("declined")
  end

  # Promotes an application from the waiting list if the mentor is now available
  def accept_from_waiting_list
    mentor = User.where(username: self.mentor_username).first
    errors.add("mentor", "not found") unless mentor
    return false unless errors.empty?

    # Re-check mentor capacity
    if mentor.mentee_count && !ValidationHelpers.mentor_available?(mentor)
      errors.add("mentor", "has reached full capacity")
    end
    return false unless errors.empty?

    # Try to accept the application
    errors.add("mentee", "already matched") unless self.accept

    return false unless errors.empty?
    true
  end
  
end
