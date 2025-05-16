get "/admin_signup" do
  # Only admins can access signup page; else redirect to login
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  erb :admin_signup
end

post "/admin_signup" do
  # Only admins can submit new admin creation
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"

  @admin = User.new
  if @admin.create_admin(params)
    @message = "New admin created successfully. Username is #{@admin.username}"
  end

  erb :admin_signup 
end 

get "/admin/dashboard" do
  # Admin dashboard with pending users and verified admins
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @pending_users = User.where(verified: false).exclude(role: 'Admin')
  @admins = User.where(role: 'Admin', verified: true)
  erb :admin_dashboard
end

post "/admin/verify/:username" do
  # Verify user by username, only for admins
  redirect "/login" unless session[:role] == "Admin"
  user = User.where(username: params[:username]).first
  user.verify if user
  redirect "/admin/dashboard"
end

get "/admin/withdrawals" do
  # Show all pending withdrawal requests to admin
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @withdrawals = Withdrawal.pending_requests
  erb :admin_withdrawals
end

post "/admin/withdrawals/:id/approve" do
  # Approve withdrawal request and update session status
  withdrawal = Withdrawal.approve(params[:id])
  if withdrawal
    Withdrawal.approve(params[:id])
    session["withdrawal_status_#{withdrawal.requester}"] = "approved"
  end
  redirect "/admin/withdrawals"
end

post "/admin/withdrawals/:id/deny" do
  # Deny withdrawal request and update session status
  withdrawal = Withdrawal.deny(params[:id])
  if withdrawal
    Withdrawal.deny(params[:id])
    session["withdrawal_status_#{withdrawal.requester}"] = "denied"
  end

  redirect "/admin/withdrawals"
end

post "/admin/set_default_capacity" do
  # Update default mentee capacity if positive integer
  value = params["default_capacity"].to_i
  if value > 0
    Setting.set("default_mentee_capacity", value)
  end
  redirect "/admin/dashboard"
end

get "/admin/users/mentors" do
  # List verified mentors and eligible 4th year mentors without badge
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @role = "Mentor"
  @users = User.where(role: "Mentor", verified: true).all

  @eligible_mentors = User.where(
    role: "Mentor",
    verified: true,
    year_of_study: "4th year",
    experienced_badge: false
  )
  erb :admin_users
end

get "/admin/view_admins" do
  # Show all admins
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @admins = User.where(role: "Admin").all
  erb :admins
end

post "/admin/users/mentors/:username/badge" do
  # Award experienced badge to eligible mentor, else show error
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  user = User.find(username: params[:username])
  if user && user.role == "Mentor" && user.year_of_study == "4th year"
    user.update(experienced_badge: true)
    redirect "/admin/users/mentors"
  else
    @error = "Invalid mentor selection."
    @role = "Mentor"
    @users = User.where(role: "Mentor", verified: true).all
    @eligible_mentors = User.where(
      role: "Mentor",
      year_of_study: "4th year",
      experienced_badge: false
    )
    erb :admin_users
  end
end

get "/admin/users/mentees" do
  # Show verified mentees after auto-moving some to waitlist
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  
  Application.auto_move_to_waitlist

  @role = "Mentee"
  @users = User.where(role: "Mentee", verified: true).all
  @eligible_mentors = []
  erb :admin_users
end 

get "/admin/reports" do
  # Show all pending reports
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @reports_by_user = Report.pending_reports
  erb :admin_reports
end

post "/admin/flag/:username" do
  # Flag a user with reason; increment flag count if applicable
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  user = User[params[:username]]
  if user
    reason = params[:reason].to_s.strip
    if reason.empty?
      @error = "Flagging reason is required."
    else
      FlaggedUser.flag(username: user.username, reason: reason, flagged_by: session[:username])

      user.increment_flag_count if user.respond_to?(:increment_flag_count)
      @message ="User #{user.username} has been flagged."
    end
  else
    @error = "User not found."
  end
  redirect "/admin/dashboard"
end

post "/admin/ignore" do
  # Ignore a report by deleting it if found
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  
  reporter = params[:reporter]
  reported_user = params[:reported_user]

  if reporter && reported_user
    deleted = Report.where(reporter: reporter, reported_user: reported_user).delete
    if deleted > 0
      @message ="Report by #{reporter} against #{reported_user} was ignored."
    else
      @error = "No matching report found"
    end
  else
    @error = "Missing report details"
  end

  redirect "/admin/reports"
end

post "/admin/unflag/:username" do
  # Remove flag from user if flagged
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"

  if FlaggedUser.flagged?(params[:username])
    FlaggedUser.unflag(params[:username])
    @message = "User #{params[:username]} has been unflagged."
  else
    @error = "User not flagged"
  end

  redirect "/admin/dashboard"
end

post "/admin/delete_user/:username" do
  # Archive and delete user and associated data
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"

  username = params[:username]
  user = User[username]

  if user

    user.archive!(deleted_by: session[:username], reason: "Flagged and deleted by admin")
    Application.where(mentee_username: username).delete
    Application.where(mentor_username: username).delete

    Match.where(mentee_username: username).delete
    Match.where(mentor_username: username).delete

    Withdrawal.where(requester: username).delete
    Withdrawal.where(target: username).delete
    
    Report.where(reported_user: username).delete
    
    FlaggedUser.where(username: username).delete
    
    user.delete

    @message = "Flagged user #{username} has bee archived and deleted"
  else
    @error = "User not found."
  end

  redirect "/admin/dashboard"
end

get "/admin/archived_users" do
  # List archived users, newest first
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @archived_users = ArchivedUser.order(Sequel.desc(:deleted_at)).all
  erb :admin_archived_users
end

get "/admin/reassign" do
  # Show unmatched mentees and available mentors for reassignment
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"

  Application.auto_move_to_waitlist

  matched_mentees = Match.select(:mentee_username)
  @unmatched_mentees = User.where(role: "Mentee", verified: true).exclude(username: matched_mentees)

  @available_mentors = User.available_mentors

  @matches = Match.active_only.all
  erb :admin_reassignments
end

post "/admin/reassign" do
  # Assign mentor to mentee if valid and mentor not full
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"

  mentee_username = params[:mentee_username]
  mentor_username = params[:mentor_username]

  mentee = User[mentee_username]
  mentor = User[mentor_username]

  if mentee && mentor && ValidationHelpers.mentor_available?(mentor)
    Match.create(mentor_username: mentor.username, mentee_username: mentee.username)
    mentor.increment_mentee_count
    @message = "Mentee #{mentee.username} has been assigned to mentor #{mentor.username}"
  else
    @error = "Could not assign: invalid users or mentor at capacity."
  end

  redirect "/admin/reassign"
end

post "/admin/unmatch" do
  # Remove mentee's match and update counts and application status
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"

  mentee_username = params[:mentee_username]

  match = Match.where(mentee_username: mentee_username).first
  if match
    mentor = User.where(username: match.mentor_username).first
    match.delete
    mentor.update(mentee_count: mentor.mentee_count - 1) if mentor
    

    app = Application.where(mentee_username: mentee_username, mentor_username: mentor.username).first
    app.update(status: "unmatched_by_admin") if app
  end

  redirect "/admin/reassign"
end