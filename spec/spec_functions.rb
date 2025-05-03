def spec_redirect_to_login
  expect(last_response).to be_redirect
  expect(last_response.location).to end_with("/login")
end

def spec_redirect_to_dashboard
  expect(last_response).to be_redirect
  expect(last_response.location).to end_with("/")
end

def spec_get_and_redirect_to_login(path, session)
  get path, {}, session
  spec_redirect_to_login
end

def spec_post_and_redirect_to_login(path, session)
  post path, {}, session
  spec_redirect_to_login
end

def spec_get_and_redirect_to_dashboard(path, session)
  get path, {}, session
  spec_redirect_to_dashboard
end

def spec_get_path_with_sessions_successful(path, session)
  get path, {}, session
  expect(last_response.status).to eq(200)
end

def spec_post_path_with_sessions_successful(path, session)
  get path, {}, session
  expect(last_response.status).to eq(200)
end

def spec_post_login_with_username_and_password(username, password)
  post "/login", "username" => username, "password" => password
end

def spec_verify_user(user)
  user.verified = true
  user.save_changes
end

def spec_param_empty(param_type)
  user = User.new
  user.signup(param_type => "")
  expect(user.errors[param_type]).to include("cannot be empty")
end

def spec_new_default_user
  user = User.new
  user.signup(
    "username" => "user", "email" => "a@gmail.com", "password" => "pass",
    "confirm_password" => "pass", "year_of_study" => "2nd year", "role" => "Mentor"
  )
  user.save_changes
  user
end

def spec_new_default_mentee
  user = User.new
  user.signup(
    "username" => "mentee", "email" => "a@gmail.com", "password" => "pass",
    "confirm_password" => "pass", "year_of_study" => "1st year", "role" => "Mentee"
  )
  user.save_changes
  user
end

def spec_new_default_mentor
  user = User.new
  user.signup(
    "username" => "mentor", "email" => "a@gmail.com", "password" => "pass",
    "confirm_password" => "pass", "year_of_study" => "2nd year", "role" => "Mentor"
  )
  user.save_changes
  user
end

def spec_new_deafult_user_with_year_and_role(year, role)
  user = User.new
  user.signup(
    "username" => "user", "email" => "a@gmail.com", "password" => "pass",
    "confirm_password" => "pass", "year_of_study" => year, "role" => role
  )
  user
end

def spec_before
  User.dataset.delete
  Application.dataset.delete
  Match.dataset.delete
end

def add_user_to_db(username, email, password, confirm_password, year_of_study, role)
  user = User.new
  user.signup(
    "username" => username, "email" => email, "password" => password,
    "confirm_password" => confirm_password, "year_of_study" => year_of_study, "role" => role
  )

  if user.errors.empty?
    user.save_changes
  end
  user
end