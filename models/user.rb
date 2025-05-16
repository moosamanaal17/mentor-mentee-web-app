# The User model handles sign-up, login, profile updates, encryption, admin creation,
# and archival logic. It also manages validation and mentorship-related functionality.

class User < Sequel::Model
  include Validation

  # Handles user registration and validation.
  def signup(params)
    username = params.fetch("username", "").strip
    email = params.fetch("email", "").strip
    password = params.fetch("password", "").strip
    confirm_password = params.fetch("confirm_password", "").strip
    year_of_study = params.fetch("year_of_study", "")
    role = params.fetch("role", "")

    validate_signup_fields(username, email, password, confirm_password)
    validate_role_constraints(role, year_of_study)

    # Set default mentee capacity from settings if user is a mentor.
    self.mentee_capacity = Setting.get("default_mentee_capacity") || 3 if role == "Mentor"
    return false unless errors.empty?

    # Assign validated attributes.
    self.username = username
    self.email = email
    self.role = role
    self.year_of_study = year_of_study

    encrypt_password(password)
    true
  end

  # Validation for signup fields
  def validate_signup_fields(username, email, password, confirm_password)
    errors.add("username", "cannot be empty") if username.empty?
    errors.add("username", "already taken") unless User.first(username: username).nil?

    errors.add("email", "cannot be empty") if email.empty?
    errors.add("email", "not valid") unless str_email_address?(email)
    errors.add("email", "already registered") if User.first(email: email)

    errors.add("password", "cannot be empty") if password.empty?
    errors.add("password", "doesn't match") if confirm_password != password
  end
    
  # Enforce role-specific validation.
  def validate_role_constraints(role, year_of_study)
    return unless role == "Mentor" || role == "Mentee"

    errors.add("year_of_study", "must be selected") if year_of_study.empty?

    if role == "Mentor" && year_of_study == "1st year"
      errors.add("role", "can't be a mentor in 1st year")
    elsif role == "Mentee" && year_of_study != "1st year"
      errors.add("role", "can only be a mentee in 1st year")
    end
  end

  def encrypt_password(password)
    # Set up AES encryption for storing password securely.
    aes = OpenSSL::Cipher.new('AES-128-CBC').encrypt
    self.iv = Sequel.blob(aes.random_iv) # Random initialisation vector.
    self.salt = Sequel.blob(OpenSSL::Random.random_bytes(16)) # Salt for key derivation.

    # Derive encryption key using PBKDF2 with the password and salt.
    aes.key = OpenSSL::PKCS5.pbkdf2_hmac_sha1(password, salt, 20_000, 16)
    self.data_crypt = Sequel.blob(aes.update(password) + aes.final)
  end
    
  # Increments the count of mentees assigned to this mentor.
  def increment_mentee_count
    self.mentee_count = mentee_count.to_i + 1
    save_changes
  end

  # Returns a list of mentors who are verified and have available capacity.
  def self.available_mentors(max_mentees = 3)
    mentors = User.where(role: "Mentor", verified: true).all
    mentors.select { |m| ValidationHelpers.mentor_available?(m) }
  end

  # Authenticates a user by attempting to decrypt the stored password using provided input.
  def login(params)
    password = params.fetch("password", "").strip

    aes = OpenSSL::Cipher.new('AES-128-CBC').decrypt
    aes.iv = iv
    aes.key = OpenSSL::PKCS5.pbkdf2_hmac_sha1(password, salt, 20_000, 16)

    begin
      decrypted_data = aes.update(data_crypt) + aes.final
      return self if decrypted_data == password
    rescue OpenSSL::Cipher::CipherError
      nil
    end
  end

  # Marks the user as verified and persists the change.
  def verify
    self.verified = true
    save_changes
  end

  # Creates an admin user with automatic username generation based on email.
  def create_admin(params)
    email = params.fetch("email", "").strip
    
    if email.empty?
      errors.add("email", "cannot be empty")
      return false
    end

    password = params.fetch("password", "").strip
    confirm_password = params.fetch("confirm_password", "").strip

    base_username = email.split("@").first.gsub(/[^a-zA-Z0-9]/, "_")
    username = generate_unique_username(base_username)

    result = self.signup("username" => username, "email" => email, "password" => password,
                          "confirm_password" => confirm_password, "year_of_study" => "", "role" => "Admin")

    if result
      self.verified = true
      self.save
      return true
    else
      return false
    end
  end

  # Generates unique username for new admins using email address used
  def generate_unique_username(base_username)
    candidate = base_username
    counter = 1
    while User.first(username: candidate)
      candidate = "#{base_username}#{counter}"
      counter += 1
    end
    candidate
  end

  # Allows a user to update their profile details with validations and optional password change.
  def update_profile(params)
    update_username(params["username"])
    update_email(params["email"])
    update_password(params["password"], params["confirm_password"])

    # Updates additional profile fields.
    self.first_name = params.fetch("first_name", "").strip
    self.last_name = params.fetch("last_name", "").strip

    # Handles profile picture upload with file type and size validation.
    if params["profile_pic"]
      tempfile = params["profile_pic"][:tempfile]
      filename = params["profile_pic"][:filename].to_s.encode("UTF-8", invalid: :replace, undef: :replace, replace: "?")
  
      errors.add("filename", "is an invalid file type") unless filename.match?(/\.(png|jpe?g)\z/i)
      errors.add("tempfile", "size too large (max 5MB)") if tempfile && tempfile.size > 5 * 1024 * 1024
  
      return false unless errors.empty?
  
      path = "public/profile_pics/#{self.username}_#{filename}"
      FileUtils.copy(tempfile.path, path)
      self.profile_pic = "/profile_pics/#{self.username}_#{filename}"
    end
  
    # Validates and updates mentor-specific attributes.
    if self.role == "Mentor"
      capacity = params.fetch("mentee_capacity", "").to_i
      if capacity <= 0
        errors.add("mentee_capacity", "must be a positive number")
        return false
      end
      self.mentee_capacity = capacity
    end
    
    # Updates background and goals for mentors and mentees.
    if self.role == "Mentor" || self.role == "Mentee"
      self.background = params.fetch("background", "")
      self.goals = params.fetch("goals", "")
    end

    save if errors.empty?
    errors.empty?
  end

  def update_username(new_username)
    new_username = new_username.to_s.strip
    if !new_username.empty? && new_username != self.username && User.first(username: new_username)
      errors.add("username", "already taken")
    elsif !new_username.empty?
      self.username = new_username
    end
  end

  def update_email(new_email)
    new_email = new_email.to_s.strip
    if !new_email.empty? && new_email != self.email
      if User.first(email: new_email)
        errors.add("email", "already taken")
      elsif !str_email_address?(new_email)
        errors.add("email", "not valid")
      else
        self.email = new_email
      end
    end
  end

  def update_password(new_password, confirm_password)
    new_password = new_password.to_s.strip
    if !new_password.empty?
      if new_password != confirm_password
        errors.add("confirm_password", "doesn't match")
      else
        encrypt_password(new_password)
      end
    end
  end

  # Increments the number of times this user has been flagged.
  def increment_flag_count
    self.flag_count ||= 0
    self.flag_count += 1
    save_changes
  end
  
  # Archives the user by storing their information in the ArchivedUser table.
  def archive!(deleted_by:, reason:)
    ArchivedUser.create(
      username: self.username,
      email: self.email,
      role: self.role,
      deleted_at: Time.now,
      deleted_by: deleted_by,
      reason: reason
    )
  end
end