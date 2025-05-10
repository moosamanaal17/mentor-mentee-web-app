get "/admin_signup" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  erb :admin_signup
end

post "/admin_signup" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"

  admin = User.new
  if admin.create_admin(params)
    @message = "New admin created successfully. Username is #{admin.username}"
  else 
    @error = "Failed to create an Admin: " + admin.errors.full_messages.join(", ")
  end
  
  erb :admin_signup
end 

get "/admin/dashboard" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @pending_users = User.where(verified: false).exclude(role: 'Admin')
  @admins = User.where(role: 'Admin', verified: true)
  erb :admin_dashboard
end

post "/admin/verify/:username" do
  redirect "/login" unless session[:role] == "Admin"
  user = User.where(username: params[:username]).first
  user.verify if user
  redirect "/admin/dashboard"
end

get "/admin/withdrawals" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @withdrawals = Withdrawal.pending_requests
  erb :admin_withdrawals
end

post "/admin/withdrawals/:id/approve" do
  Withdrawal.approve(params[:id])
  redirect "/admin/withdrawals"
end

post "/admin/withdrawals/:id/deny" do
  Withdrawal.deny(params[:id])
  redirect "/admin/withdrawals"
end

post "/admin/set_default_capacity" do
  value = params["default_capacity"].to_i
  if value > 0
    Setting.set("default_mentee_capacity", value)
  end
  redirect "/admin/dashboard"
end

get "/admin/users/mentors" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @role = "Mentor"
  @users = User.where(role: "Mentor", verified: true).all

  @eligible_mentors = User.where(
    role: "Mentor",
    year_of_study: "4th year",
    experienced_badge: false
  )
  erb :admin_users
end

post "/admin/users/mentors/:username/badge" do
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
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @role = "Mentee"
  @users = User.where(role: "Mentee", verified: true).all
  @eligible_mentors = []
  erb :admin_users
end 

get "/admin/matches" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @matches = Match.all
  erb :admin_matches
end
