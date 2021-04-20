##
# User
class User < ApplicationRecord
  include ClassyEnum::ActiveRecord
  classy_enum_attr :role, class_name: 'Role', allow_blank: true, allow_nil: true

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :invitable,
         :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable,
         :invitable
  attr_accessor :skip_password_validation # virtual attribute to skip password validation while saving
  model_stamper
  acts_as_paranoid
  stampable optional: true
  # -- Scope methods start --
  scope :query,
        lambda { |query|
          where(
            'users.email ILIKE :query
OR users.first_name ILIKE :query
OR users.last_name ILIKE :query
OR users.password ILIKE :query',
            query: "%#{query}%"
          )
        }

  # -- Scope methods end --

  # -- Sort methods start --

  ##
  # +SortOption+ Sort by first_name
  # @!scope class
  # @return (Sort Option)
  sort_option :first_name, -> { order('LOWER(users.first_name)') }
  # -- Sort methods end --

  # -- Instance methods start --

  alias_attribute :to_s, :first_name
  def reset_login_password
    new_password = Devise.friendly_token(50)
    self.reset_password(new_password, new_password)
    self.send_reset_password_instructions
  end

  def password_required?
    return false if skip_password_validation
    super
  end
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
