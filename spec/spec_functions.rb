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
  post path, {}, session
  expect(last_response.status).to eq(200)
end

def spec_post_login_with_username_and_password(username, password)
  post "/login", "username" => username, "password" => password
end

def spec_param_empty(param_type)
  user = User.new
  user.signup(param_type => "")
  expect(user.errors[param_type]).to include("cannot be empty")
  false
end

def spec_new_default_user_with_year_and_role(year, role)
  username = role.downcase
  email = "#{role.downcase}@gmail.com"
  counter = 1

  while User.where(username: username).any?
    username = "#{role.downcase}#{counter}"
    email = "#{role.downcase}#{counter}@gmail.com"
    counter += 1
  end

  user = User.new
  valid = user.signup("username" => username, "email" => email, "password" => "pass",
                      "confirm_password" => "pass", "year_of_study" => year, "role" => role)
  user.verified = true
  user.save_changes if valid
  
  user
end

def spec_new_default_application_with_mentor_and_mentee(mentor, mentee)
  application = Application.new
  application.submit("justification" => "justification", "mentor_username" => mentor.username,
                      "mentee_username" => mentee.username)
  application
end

def spec_before
  User.dataset.delete
  Application.dataset.delete
  Match.dataset.delete
  Report.dataset.delete
  Withdrawal.dataset.delete
  Setting.dataset.delete
  ArchivedUser.dataset.delete
  FlaggedUser.dataset.delete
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