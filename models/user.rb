class User < Sequel::Model
  include Validation

  def signup(params)
    username = params.fetch("username", "").strip
    errors.add("username", "cannot be empty") if username.empty?
    errors.add("username", "already taken") unless User.first(username: username).nil?

    email = params.fetch("email", "").strip
    errors.add("email", "cannot be empty") if email.empty?
    errors.add("email", "not valid") unless str_email_address?(email)
    errors.add("email", "already registered") if User.first(email: email)

    password = params.fetch("password", "").strip
    errors.add("password", "cannot be empty") if password.empty?

    confirm_password = params.fetch("confirm_password", "").strip
    errors.add("password", "doesn't match") if confirm_password != password

    year_of_study = params.fetch("year_of_study", "")
    role = params.fetch("role", "")

    if role == "Mentor" || role == "Mentee"
      errors.add("year_of_study", "must be selected") if year_of_study.empty?

      if role == "Mentor" && year_of_study == "1st year"
        errors.add("role", "can't be a mentor in 1st year")
      elsif role == "Mentee" && year_of_study != "1st year"
        errors.add("role", "can only be a mentee in 1st year") 
      end
    end

    if role == "Mentor"
      self.mentee_capacity = Setting.get("default_mentee_capacity") || 3
    end

    return false unless errors.empty?

    self.username = username
    self.email = email
    self.role = role
    self.year_of_study = year_of_study

    # Set up AES for encryption.
    aes = OpenSSL::Cipher.new('AES-128-CBC').encrypt

    # Generate a random IV.
    self.iv = Sequel.blob(aes.random_iv)

    # Generate a random salt.
    self.salt = Sequel.blob(OpenSSL::Random.random_bytes(16))

    # Get the key from the password and salt.
    aes.key = OpenSSL::PKCS5.pbkdf2_hmac_sha1(password, salt, 20_000, 16)

    self.data_crypt = Sequel.blob(aes.update(password) + aes.final)

    true
  end

  def increment_mentee_count
    self.mentee_count = mentee_count.to_i + 1
    save_changes
  end

  def self.available_mentors(max_mentees = 3)
    mentors = User.where(role: "Mentor", verified: true).all
    mentors.select { |m| ValidationHelpers.mentor_available?(m) }
  end

  def login(params)
    password = params.fetch("password", "").strip

    # Set up AES for decryption.
    aes = OpenSSL::Cipher.new('AES-128-CBC').decrypt

    # Set the IV.
    aes.iv = iv

    # Get the key from the password and salt.
    aes.key = OpenSSL::PKCS5.pbkdf2_hmac_sha1(password, salt, 20_000, 16)

    begin
      decrypted_data = aes.update(data_crypt) + aes.final
      return self if decrypted_data == password
    rescue OpenSSL::Cipher::CipherError
      nil
    end
  end

  def verify
    self.verified = true
    save_changes
  end

  def create_admin(params)

    self.email = params.fetch("email", "").strip
    password = params.fetch("password", "").strip
    confirm_password = params.fetch("confirm_password", "").strip

    errors.add("email", "cannot be empty") if email.empty?
    errors.add("email", "not valid") unless str_email_address?(email)
    errors.add("email", "already registered") if User.first(email: email)

    errors.add("password", "cannot be empty") if password.empty?
    errors.add("password", "doesn't match") if confirm_password != password

    base_username = email.split("@").first.gsub(/[^a-zA-Z0-9]/, "_")
    username = base_username
    counter = 1
    while User.first(username: username)
      username = "#{base_username}#{counter}"
      counter += 1
    end

    self.username = username
    self.role = "Admin"
    self.verified = true

    return false unless errors.empty?

    aes = OpenSSL::Cipher.new('AES-128-CBC').encrypt
    self.iv = Sequel.blob(aes.random_iv)
    self.salt = Sequel.blob(OpenSSL::Random.random_bytes(16))
    aes.key = OpenSSL::PKCS5.pbkdf2_hmac_sha1(password, salt, 20_000, 16)  
    self.data_crypt = Sequel.blob(aes.update(password) + aes.final)
  
    save
    true
  end

  def update_profile(params)
    new_username = params["username"].to_s.strip
    if !new_username.empty? && new_username != self.username && User.first(username: new_username)
      errors.add("username", "already taken")
    elsif !new_username.empty?
      self.username = new_username 
    end

    new_email = params["email"].to_s.strip
    if !new_email.empty? && new_email != self.email
      if User.first(email: new_email)
        errors.add("email", "already taken")
      elsif !str_email_address?(new_email)
        errors.add("email", "not valid") 
      else
        self.email = new_email
      end
    end

    new_password = params["password"].to_s.strip
    confirm_password = params["confirm_password"].to_s.strip
    if !new_password.empty?
      if new_password != confirm_password
        errors.add("confirm_password", "doesn't match")
      else
        aes = OpenSSL::Cipher.new('AES-128-CBC').encrypt
        self.iv = Sequel.blob(aes.random_iv)
        self.salt = Sequel.blob(OpenSSL::Random.random_bytes(16))
        aes.key = OpenSSL::PKCS5.pbkdf2_hmac_sha1(new_password, salt, 20_000, 16)  
        self.data_crypt = Sequel.blob(aes.update(new_password) + aes.final)    
      end
    end

    self.first_name = params.fetch("first_name", "").strip
    self.last_name = params.fetch("last_name", "").strip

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
  
    if self.role == "Mentor"
      capacity = params.fetch("mentee_capacity", "").to_i
      if capacity <= 0
        errors.add("mentee_capacity", "must be a positive number")
        return false
      end
      self.mentee_capacity = capacity
    end
    
    if self.role == "Mentor" || self.role == "Mentee"
      self.background = params.fetch("background", "")
      self.goals = params.fetch("goals", "")
    end

    save if errors.empty?
    errors.empty?
  end

  def increment_flag_count
    self.flag_count ||= 0
    self.flag_count += 1
    save_changes
  end
  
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
