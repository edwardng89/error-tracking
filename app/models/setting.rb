##
# Project Level Settings
class Setting < ApplicationRecord
  acts_as_paranoid
  stampable optional: true
  belongs_to :email_template

  belongs_to :lost_password_email, class_name: 'EmailTemplate', optional: true

  belongs_to :email_verification, class_name: 'EmailTemplate', optional: true
  # -- Scope methods start --
  scope :query,
        lambda { |query|
          where('settings.sender_address ILIKE :query', query: "%#{query}%")
        }

  # -- Scope methods end --

  # -- Sort methods start --
  # -- Sort methods end --

  mount_uploader :email_footer, SignatureUploader
  mount_uploader :email_header, SignatureUploader
  # -- Instance methods start --
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
