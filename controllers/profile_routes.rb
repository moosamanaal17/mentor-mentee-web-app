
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
  @user = User.where(username: session[:username]).first

  result = @user.update_profile(params)

  if result
    redirect "/profile"
  else
    @error = @user.errors
    erb :edit_profile
  end
end
