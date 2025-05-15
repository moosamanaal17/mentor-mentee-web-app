get "/" do
  redirect "/login" unless session[:logged_in] # Redirect to login if not logged in.
  case session[:role]
  when "Admin"
    redirect "/admin/dashboard"
  when "Mentor"
    redirect "/mentor/dashboard"
  when "Mentee"
    redirect "/mentee/dashboard"
  else
    redirect "/logout"
  end
end

get "/login" do
  redirect "/" if session[:logged_in] # If already logged in redirect to index.
  erb :login
end

post "/login" do
  @error = "Username/Password combination incorrect"
  user = User.where(username: params.fetch("username", "").strip).first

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

  erb :login # If login fails show the log in page.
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

  @user.errors.add("terms", "must be accepted") if params["terms"] != "on"

  if @user.signup(params)
    @user.role = params["role"]
    @user.verified = @user.role == "Admin"
    @user.save
    redirect "/login" # After successful singup redirect to login page so that user can login using the credentials.
  end

  erb :signup # If signup fails show signup page again.
end

get "/terms" do
  erb :terms
end
