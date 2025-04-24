def spec_redirect_to_login
  expect(last_response).to be_redirect
  expect(last_response.location).to end_with("/login")
end

def spec_get_and_redirect_to_login(path, session)
  get path, {}, session
  spec_redirect_to_login
end

def spec_dashboard_access(path, session)
  get path, {}, session
  expect(last_response).to be_ok
end

def spec_before
  User.dataset.delete
end