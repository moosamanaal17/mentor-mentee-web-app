
get "/profile" do
  redirect "/login" unless session[:logged_in]
  @user = User.where(username: session[:username]).first
  erb :profile
end

get "/profile/edit" do
  redirect "/login" unless session[:logged_in]
  @user = User.where(username: session[:username]).first
  erb :edit_profile
end

post "/profile/edit" do
  redirect "/login" unless session[:logged_in]
  @user = User.find_by_username(session[:username])

  result = @user.update_profile(params)

  if result[:success]
    redirect "/profile"
  else
    @error = result[:error]
    erb :edit_profile
  end
end
