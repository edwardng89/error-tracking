##
# How many times errors happened
class Tempest::Occurrences < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  acts_as_paranoid
  stampable optional: true

  belongs_to :application_error, class_name: '::ApplicationError', optional: true
  # -- Scope methods start --
  scope :query, lambda { |query|
    where('occurrences.environment ILIKE :query', query: "%#{query}%")
  }

  ##
  # @!scope class
  # Returns all application errors ordered by the most recent occurrence date
  # @return (Scope)
  scope :sort_newest, lambda {
    scope :sort_newest, -> { order(occurred_at: :desc) }
  }

  ##
  # @!scope class
  # Returns all application errors ordered by the oldest occurrence date
  # @return (Scope)
  scope :sort_oldest, lambda {
    scope :sort_oldest, -> { order(occurred_at: :asc) }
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
