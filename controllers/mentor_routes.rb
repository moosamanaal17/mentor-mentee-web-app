get "/mentor/dashboard" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentor"
  erb :mentor_dashboard
end

#application viewing for mentors
get "/mentor/applications" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentor"
  @applications = Application.where(mentor_username: session[:username], status: "pending")
  mentor = User.where(username: session[:username]).first
  @capacity_reached = (mentor.mentee_count || 0) >= (mentor.mentee_capacity || 3)
  erb :mentor_applications
end

#mentors accepting/declining an Application
post "/mentor/accept/:mentee_username" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentor"
  application = Application.where(mentor_username: session[:username],
                                  mentee_username: params[:mentee_username]).first
  application.accept if application
  redirect "/mentor/applications"
end

post "/mentor/decline/:mentee_username" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentor"

  application = Application.where(mentor_username: session[:username],
                                  mentee_username: params[:mentee_username]).first
  application.decline if application
  redirect "/mentor/applications"
end

post "/mentor/report/:mentee_username" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentor"

  reason = params["reason"].to_s.strip
  if reason.empty?
    @error = "Please provide a reason for reporting this mentee."
    redirect "/mentor/applications"
  else
    Report.create_report(session[:username], params[:mentee_username], "Mentee", reason)
    @message = "Mentee reported successfully."
    redirect "/mentor/applications"
  end
end

##mentee == mentor??
## variables may need to be present in both get and post
get "/mentee/waiting-list" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentor"

  Application.auto_move_to_waitlist
  
  @mentor = User.where(username: session[:username]).first
  @mentee_count = @mentor&.mentee_count.to_i
  @max_capacity = @mentor&.mentee_capacity || Setting.get("default_mentee_capacity").to_i
  @at_capacity = @mentee_count >= @max_capacity

  @waiting_list = Application.waiting_list

  erb :waiting_list
end

post "/mentor/waiting-list/accept/:mentee_username" do 
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentor"

  application = Application.where(mentor_username: session[:username], mentee_username: params[:mentee_username]).first

  if application.nil?
    @error = "Application not found."
  elsif !application.accept_from_waiting_list
    @error = application.errors.full_messages.first
  else
    redirect "/mentee/waiting-list"
  end
  
  @waiting_list = Application.waiting_list
  erb :waiting_list
end

#view assigned mentor (for mentor)
get "/mentor/matches" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentor"

  withdrawn = Application.where(
    mentor_username: session[:username],
    status: "withdrawn"
  ).map(:mentee_username)

  @matches = Match.active_only
    .where(mentor_username: session[:username])
    .exclude(mentee_username: withdrawn)
    .all
    
  @mentees = User.where(username: @matches.map { |m| m.mentee_username }).all

  @withdrawal_alerts = Withdrawal.where(
    target: session[:username],
    role: "Mentee",
    status: "pending"
  ).map { |w| { mentee: w.requester, justification: w.justification } }
  
  erb :mentor_matches
end

get "/mentor/withdraw/:mentee_username" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentor"
  @mentee_username = params[:mentee_username]
  erb :withdraw_request
end

post "/mentor/withdraw/:mentee_username" do
  result = Withdrawal.submit(session[:username], params[:mentee_username], "Mentor", params[:justification])
  if result
    redirect "/mentor/dashboard"
  else
    @mentee_username = params[:mentee_username]
    @error = "Justification required."
    erb :withdraw_request
  end
end

