# Model class for customers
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

    return false unless errors.empty?

    self.username = username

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
