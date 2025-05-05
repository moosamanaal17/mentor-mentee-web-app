get "/admin_signup" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  erb :admin_signup
end

post "/admin_signup" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"

  result = User.create_admin(params["email"], params["password"])

  if result[:success]
    @message = "New admin created successfully. Username is #{result[:username]}"
  else 
    @error = "Failed to create an Admin"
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
  User.verify(params[:username]) 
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

