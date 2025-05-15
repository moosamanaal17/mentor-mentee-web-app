# Show current user's profile if logged in
get "/profile" do
  redirect "/login" unless session[:logged_in]
  @user = User.where(username: session[:username]).first
  erb :profile
end

# Display profile edit form if logged in
get "/profile/edit" do
  redirect "/login" unless session[:logged_in]
  @user = User.where(username: session[:username]).first
  erb :edit_profile
end

# Update profile on form submission; redirect on success, re-render with errors otherwise
post "/profile/edit" do
  redirect "/login" unless session[:logged_in]
  @user = User.where(username: session[:username]).first

  if @user.update_profile(params)
    redirect "/profile"
  else
    @error = @user.errors
    erb :edit_profile
  end
end