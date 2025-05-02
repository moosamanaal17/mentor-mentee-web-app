class Application < Sequel::Model(:applications)
  def self.submit(params)
    justification = params[:justification].to_s.strip

    if justification.empty? || justification.split.size > 100
      return { success: false, error: "justification is required and must be 100 words or fewer." }
    end 

    existing = Application.where(
      mentee_username: params[:mentee_username],
      mentor_username: params[:mentor_username]
    ).first

    if existing
      return { success: false, error: "You have already applied to this mentor." }
    end

    mentor = User.where(username: params[:mentor_username], role: "Mentor", verified: true).first
    if mentor && (mentor.mentee_count || 0) >= 3
      return { success: false, error: "This mentor is no longer available." }
    end

    if User.available_mentors.empty?
      #special waiting application created when no mentors available
      Application.create(
        mentee_username: params[:mentee_username],
        mentor_username: "none",
        justification: justification,
        status: "waiting",
        created_at: Time.now
      )
      return { success: false, error: "No mentors currently available. You have been added to the waiting list." }
    end 

    Application.create(
      mentee_username: params[:mentee_username],
      mentor_username: params[:mentor_username],
      justification: justification,
      status: "pending",
      created_at: Time.now
    )
    { success: true }
  end

  def self.waiting_list 
    one_week_ago = Time.now - 7 * 24 * 60 * 60
    Application.where(status: "waiting").or(
      status: "pending", created_at: ..one_week_ago
    )
  end
  
  def self.unavailable_notifications(mentee_username)
    applications = where(mentee_username: mentee_username, status: "pending").all
    full_mentor_usernames = applications.map(&:mentor_username).select do |mentor|
      m = User.where(username: mentor).first
      m && m.mentee_count && m.mentee_count >= 3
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

