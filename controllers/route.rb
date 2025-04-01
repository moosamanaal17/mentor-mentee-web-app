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
  username = params.fetch("username", "").strip
  user = User.where(username: username).first

  if user && user.login(params)
    if user.verified 
      session[:logged_in] = true
      session[:username] = username
      session[:email] = user.email
      session[:role] = user.role

      case user.role
      when "Admin"
        redirect "/admin/dashboard"
      when "Mentor, Mentee"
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
    @user.verified = @user.role == "Admin"
    @user.save
    redirect "/login" #after successful singup redirect to login page so that user can login using the credentials
  end

  erb :signup #if signup fails show signup page again
end

get "/terms" do
  erb :terms
end
get "/admin_signup" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  erb :admin_signup
end

post "/admin_signup" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"

  email = params["email"].to_s.strip
  password = params["password"].strip
  confirm = params["confirm_password"].strip

  if password != confirm
    @error = "Passwords do not match"
    return erb :admin_signup
  end

  base_username = email.split("@").first.gsub(/[^a-zA-Z0-9]/, "_")
  username = base_username
  counter = 1
  while User.first(username: username)
    username = "#{base_username}#{counter}"
    counter += 1
  end

  new_admin = User.new
  new_admin_params = {
    "username" => username,
    "email" => email,
    "password" => password,
    "confirm_password" => password,
    "role" => "Admin",
    "year_of_study" => ""
  }

  if new_admin.signup(new_admin_params)
    new_admin.verified = true
    new_admin.save
    @message = "new admin created successfully. Username is #{username}"
  else
    @error = "Failed to create an Admin"
  end

  erb :admin_signup
end 

get "/index" do
  redirect "/login" unless session[:logged_in] #redirect to login if not logged in
  erb :index
end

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

  if params[:profile_pic]
    tempfile = [:profile_pic][:tempfile]
    filename = [:profile_pic][:filename]

    if filename && filename.match?(/\.(png|jpe?g)\z/i) && tempfile.size <= 5 * 1024 * 1024 
      path = "public/uploads/#{@user.username}_#{filename}"
      @user.profile_pic = "/uploads/#{@user.username}_#{filename}"
    else
      @error = "Invalid file type or file size too large (max 5MB)"
      return erb :edit_profile
    end
  end

  @user.background = params[:background]
  @user.goals = params[:goals]
  @user.save
  redirect "/profile"
end

get "/admin/dashboard" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  @pending_users = User.where(verified: false).exclude(role: 'Admin')
  @admins = User.where(role: 'Admin', verified: true)
  erb :admin_dashboard
end

get "/mentor/dashboard" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  erb :mentor_dashboard
end

get "/mentee/dashboard" do
  redirect "/login" unless session[:logged_in] && session[:role] == "Admin"
  erb :mentee_dashboard
end

post "/admin/verify/:username" do
  redirect "/login" unless session[:role] == "Admin"
  user = User.where(username: params[:username]).first
  if user
    user.verified = true
    user.save
  end
  redirect "/admin/dashboard"
end

get "/logout" do
  session.clear
  erb :logout
end
