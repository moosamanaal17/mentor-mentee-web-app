get "/" do
  redirect "/login" unless session[:logged_in] #redirect to login if not logged in
  @logged_in = session[:logged_in]
  @username = session[:username]
  @email = session[:email]
  erb :index
end


get "/login" do
  redirect "/" if session[:logged_in] #if already logged in redirect to index
  erb :login
end

post "/login" do
  @error = "Username/Password combination incorrect"
  username = params.fetch("username", "").strip
  user = User.where(username: username).first

  unless user.nil?
    if user.login(params)  
      session[:logged_in] = true
      session[:username] = username
      session[:email] = user.email
      redirect "/index" #successful login redirects to index page
    end
  end

  erb :login #if login fails show the log in page

end

get "/logout" do
  session.clear
  erb :logout
end

get "/signup" do
  redirect "/" if session[:logged_in] #if already logged in redirect to index page
  @user = User.new
  erb :signup
end


post "/signup" do
  @error = "Please correct the information below"
  @user = User.new

  year_of_study = params[:year_of_study].to_s
  role = params[:role].to_s

  # Validation logic
  if ((year_of_study == "1st_year" && role == "mentee") || ((year_of_study == "2nd_year" || year_of_study == "3rd_year" || year_of_study == "4th_year") && role == "mentor"))
    redirect "/login"
  else
    @error = "Invalid year and role combination."
    return erb :signup
  end



  if @user.signup(params)
    @user.save
    redirect "/login" #after successful singup redirect to login page so that user can login using the credentials
  end

  erb :signup #if signup fails show signup page again
end


get "/index" do
  redirect "/login" unless session[:logged_in] #redirect to login if not logged in
  erb :index
end

get "/profile" do
  redirect "/login" unless session[:logged_in]
  erb :profile
end

get "/logout" do
  session.clear
  erb :logout
end


get '/MentorSignup' do 
  erb :MentorSignup 
end 

get '/MenteeSignup' do 
  erb :MenteeSignup 
end 

get '/AdminSignup' do 
  erb :AdminSignup 
end 

