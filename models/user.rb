class User < Sequel::Model
  include Validation

  def signup(params)
    username = params.fetch("username", "").strip
    errors.add("username", "cannot be empty") if username.empty?
    errors.add("username", "already taken") unless User.first(username: username).nil?

    email = params.fetch("email", "").strip
    errors.add("email", "cannot be empty") if email.empty?
    errors.add("email", "not valid") unless str_email_address?(email)

    password = params.fetch("password", "").strip
    errors.add("password", "cannot be empty") if password.empty?

    confirm_password = params.fetch("confirm_password", "").strip
    errors.add("password", "doesn't match") if confirm_password != password

    year_of_study = params.fetch("year_of_study", "")

    role = params.fetch("role", "")

    if role == "Mentor" || role == "Mentee"
      errors.add("year_of_study", "must be selected")if year_of_study.empty?

      if role == "Mentor" && year_of_study == "1st year"
        errors.add("role", "can't be a mentor in 1st year")
      elsif role == "Mentee" && year_of_study != "1st year"
        errors.add("role", "can only be a mentee in 1st year") 
      end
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

  def self.increment_mentee_count(username)
    mentor = User.where(username: username).first
    return unless mentor

    mentor[:mentee_count] ||= 0
    mentor[:mentee_count] += 1
    mentor.save
  end

  def self.available_mentors(max_mentees = 3)
    mentors = User.where(role: "Mentor", verified: true).all
    mentor.select { |m| ValidationHelpers.mentor_available?(m, max_mentees) }
  end

  def self.available_mentors_excluding_applied(mentee_username)
    applied_usernames = Application.where(mentee_username: mentee_username).map(:mentor_username)
    User.where(role: "Mentor", verified: true)
          .exclude(username: mentee_username)
          .exclude(username: applied_usernames)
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
end
