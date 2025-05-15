# The Setting model maps to the :default_settings table.
# It manages key-value configuration pairs used across the application.

class Setting < Sequel::Model(:default_settings)
  # Allows manual control over the primary key, preventing automatic restrictions.
  unrestrict_primary_key 
  
  # Retrieves the value associated with a given key.
  # Returns nil if the key does not exist.
  def self.get(key)
    setting = self.where(key: key).first
    setting&.value
  end

  # Updates the value for an existing key, or creates a new setting if it does not exist.
  def self.set(key, value)
    setting = self.where(key: key).first
    if setting
      setting.update(value: value)
    else
      self.create(key: key, value: value)
    end
  end

end
