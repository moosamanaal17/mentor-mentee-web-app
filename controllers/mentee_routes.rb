get "/mentee/dashboard" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentee"
  @applications = Application.where(mentee_username: session[:username])
  @notifications = Application.unavailable_notifications(session[:username])
  erb :mentee_dashboard
end

# View available mentors (for mentees).
get "/mentors" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentee"
  
  match = Match.active_only.where(mentee_username: session[:username]).first
  if match
    session[:block_browsing] = "You are already matched with a mentor. You cannot apply to more mentors."
    redirect "/mentee/dashboard"
  end
  
  all_verified_mentors = User.where(role: "Mentor", verified: true).exclude(username: session[:username])
  
  @mentors = all_verified_mentors.reject do |mentor|
    mentor.mentee_count && !ValidationHelpers.mentor_available?(mentor)
  end

  @applied = Application.where(mentee_username: session[:username]).map(:mentor_username)
  
  erb :mentors
end

# Submit mentor preferences with justification.
post "/mentors/apply/:mentor_username" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentee"
  params["mentee_username"] = session[:username]
  @application = Application.new 

  if @application.submit(params)
    redirect "/mentee/dashboard"
  else
    @mentors = User.where(role: "Mentor", verified: true).exclude(username: session[:username])
    @applied = Application.where(mentee_username: session[:username]).map(:mentor_username)
    erb :mentors
  end
end

# Reporting a mentor.
post "/mentors/report/:mentor_username" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentee"
  
  reason = params["reason"].to_s.strip
  if reason.empty?
    @error = "Please provide a reason for reporting this mentor."
    redirect "/mentors"
  else
    Report.create_report(session[:username], params[:mentor_username], "Mentor", reason)
    @message = "Mentor reported successfully."
    redirect "/mentors"
  end
end

# View assigned mentor (for mentee).
get "/mentee/match" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentee"
  @match = Match.active_only.where(mentee_username: session[:username]).first
  @mentor = User.where(username: @match.mentor_username).first if @match
  erb :mentee_match
end

get "/mentee/withdraw" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Mentee"
  @match = Match.active_only.where(mentee_username: session[:username]).first
  redirect "/mentee/dashboard" unless @match
  erb :withdraw_request
end

post "/mentee/withdraw" do
  result = Withdrawal.submit(session[:username], params[:mentor_username], "Mentee", params[:justification])
  if result
    redirect "/mentee/dashboard"
  else
    @error = "Justification required."
    erb :withdraw_request
  end
end

