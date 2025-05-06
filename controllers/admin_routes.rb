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