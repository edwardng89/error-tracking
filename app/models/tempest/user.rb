##
# User
class Tempest::User < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  include ClassyEnum::ActiveRecord
  classy_enum_attr :role, class_name: 'Role', allow_blank: true,
                          allow_nil: true

  model_stamper
  acts_as_paranoid
  stampable optional: true

  has_many :application_errors, class_name: '::ApplicationError', dependent: :restrict_with_error

  has_many :error_reviews, class_name: '::ErrorReview', dependent: :restrict_with_error
  accepts_nested_attributes_for :application_errors
  accepts_nested_attributes_for :error_reviews
  # -- Scope methods start --
  scope :query, lambda { |query|
    where("users.email ILIKE :query
OR users.first_name ILIKE :query
OR users.last_name ILIKE :query
OR users.password ILIKE :query", query: "%#{query}%")
  }

  # -- Scope methods end --

  # -- Sort methods start --

  ##
  # +SortOption+ Sorts by first name
  # @!scope class
  # @return (Sort Option)
  sort_option :first_name, lambda {
    order('UPPER(first_name)')
  }
  # -- Sort methods end --

  # -- Instance methods start --

  alias_attribute :to_s, :email
  ##
  # To initialize tokens for letter template content
  def to_liquid
    UserMergeField.new(self)
  end

  def name
    [first_name, last_name].reject(&:blank?).join(" ").presence || email
  end
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end

class UserMergeField < Liquid::Drop
  def initialize(user)
    @user = user
    @user = user.respond_to?(:recipient) && user.recipient.present? ? user.recipient : user&.user
    return unless user.trigger_record_id.present?

    # Auto Comm records
    class_name = user.trigger_record_type.present? ? user.trigger_record_type : user.comm_trigger.anchor_model
    @trigger_record = class_name.constantize.find(user.trigger_record_id)
    instance_variable_set('@' + class_name.to_s.gsub('Tempest::', '').underscore.parameterize,
                          class_name.constantize.find(user.trigger_record_id))
  end

  # -- Liquid methods start --
  private def password_reset_url_description
    'liquid token for reset password url'
  end
  def password_reset_url
    Rails.application.routes.url_helpers.edit_person_password_url(reset_password_token:
                                   @User.send(:set_reset_password_token))
  end
  private def signup_confirmation_url_description
    'liquid token for password confirmation'
  end
  def signup_confirmation_url
    Rails.application.routes.url_helpers.person_confirmation_url(confirmation_token:
                                   @User.send(:generate_confirmation_token))
  end
  # -- Liquid methods end --
end
