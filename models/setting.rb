class Setting < Sequel::Model(:default_settings)
  unrestrict_primary_key 
  
  def self.get(key)
    setting = self.where(key: key).first
    setting&.value
  end

  def self.set(key, value)
    setting = self.where(key: key).first
    if setting
      setting.update(value: value)
    else
      self.create(key: key, value: value)
    end
  end

end