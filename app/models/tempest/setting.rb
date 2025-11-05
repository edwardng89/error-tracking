##
# Project Level Settings
class Tempest::Setting < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  acts_as_paranoid
  stampable optional: true

  mount_uploader :email_footer, FileUploader
  mount_uploader :email_header, FileUploader

  belongs_to :email_verification, class_name: '::EmailTemplate', optional: true

  belongs_to :lost_password_email, class_name: '::EmailTemplate', optional: true
  # -- Scope methods start --
  scope :query, lambda { |query|
    where('settings.sender_address ILIKE :query', query: "%#{query}%")
  }

  # -- Scope methods end --

  # -- Sort methods start --
  # -- Sort methods end --

  # -- Instance methods start --
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
