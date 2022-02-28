class User < Tempest::User
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :invitable,
         :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable,
         :trackable,
         :invitable
  attr_accessor :skip_password_validation
  def reset_login_password
    new_password = Devise.friendly_token(50)
    self.reset_password(new_password, new_password)
    self.send_reset_password_instructions
  end

  def password_required?
    return false if skip_password_validation
    super
  end
end
