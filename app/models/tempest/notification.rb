##
# Notify to users/leaders
class Tempest::Notification < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  include ClassyEnum::ActiveRecord
  classy_enum_attr :severity, class_name: 'Severity', allow_blank: true,
                              allow_nil: true

  acts_as_paranoid
  stampable optional: true

  belongs_to :application_error, class_name: '::ApplicationError', optional: true

  belongs_to :project, class_name: '::Project', optional: true
  # -- Scope methods start --
  scope :query, lambda { |query|
    where('notifications.notify_email ILIKE :query', query: "%#{query}%")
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
