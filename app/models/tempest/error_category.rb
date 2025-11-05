##
# Defines the category or type of the error (e.g. “API”, “Network”, “Database”).
class Tempest::ErrorCategory < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  acts_as_paranoid
  stampable optional: true

  has_many :application_errors, class_name: '::ApplicationError', dependent: :restrict_with_error
  accepts_nested_attributes_for :application_errors
  # -- Scope methods start --
  scope :query, lambda { |query|
    where('error_categories.name ILIKE :query', query: "%#{query}%")
  }

  # -- Scope methods end --

  # -- Sort methods start --
  # -- Sort methods end --

  # -- Instance methods start --

  alias_attribute :to_s, :name
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
