##
# Tracks how long a user spends reviewing or handling a specific application error
class Tempest::ErrorReview < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  acts_as_paranoid
  stampable optional: true

  belongs_to :application_error, class_name: '::ApplicationError', optional: true

  belongs_to :user, class_name: '::User', optional: true
  # -- Scope methods start --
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
