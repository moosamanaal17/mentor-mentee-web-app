get "/" do
  redirect "/login" unless session[:logged_in] #redirect to login if not logged in
  case session[:role]
  when "Admin"
    redirect "/admin/dashboard"
  when "Mentor"
    redirect "/mentor/dashboard"
  when "Mentee"
    redirect "/mentee/dashboard"
  else
    erb :index
  end
end


get "/login" do
  redirect "/" if session[:logged_in] #if already logged in redirect to index
  erb :login
end

post "/login" do
  @error = "Username/Password combination incorrect"
  user = User.find_by_username(params.fetch("username", "").strip)

  if user && user.login(params)
    if user.verified 
      session[:logged_in] = true
      session[:username] = user.username
      session[:email] = user.email
      session[:role] = user.role

      case user.role
      when "Admin"
        redirect "/admin/dashboard"
      when "Mentor", "Mentee"
        redirect "/profile"
      else 
        redirect "/"
      end
    else
      @error = "Account pending admin verification"
    end
  end

  erb :login #if login fails show the log in page

end

get "/logout" do
  session.clear
  erb :logout
end

get "/signup" do
  redirect "/" if session[:logged_in]
  @user = User.new
  erb :signup
end


post "/signup" do
  @error = "Please correct the information below"
  @user = User.new

  if params["terms"] != "on"
    @user.errors.add("terms", "must be accepted")
    return erb :signup
  end

  if @user.signup(params)
    @user.role = params["role"]
    @user.verified = @user.role == "Admin"
    @user.save
    redirect "/login" #after successful singup redirect to login page so that user can login using the credentials
  end

  erb :signup #if signup fails show signup page again
end

get "/terms" do
  erb :terms
end
