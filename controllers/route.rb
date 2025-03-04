get "/" do
  redirect "/login" unless session["logged_in"]
  erb :index
end

get "/login" do
  erb :login
end

post "/login" do
  @username = params.fetch("username", "")
  @password = params.fetch("password", "")
  @error = nil

  if @username == "user" && @password == "pass"
    session["logged_in"] = true
    redirect "/"
  else
    @error = "Username/Password combination incorrect"
  end

  erb :login
end

get "/logout" do
  session.clear
  erb :logout
end

get "/signup" do
  erb :signup
end

post '/signup' do
  @email = params.fetch ('email', '')
  @username = params.fetch('username', '')
  @password = params.fetch('password', '')
  @confirm_password = params.fetch('confirm_password', '')
  @role = params.fetch('role', '')
  @year_of_study = params.fetch('year_of_study', '')
  @background = params.fetch('background', '')
  @goals = params.fetch('goals', '')
  @error = nil

  # Check if passwords match
  if @password != @confirm_password
    @error = "Passwords do not match."
    return erb :signup
  end

  # Validate that a role is selected
  if @role.empty?
    @error = "Please select a role."
    return erb :signup
  end

  redirect '/login'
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

get "/profile" do
  erb :profile
end
