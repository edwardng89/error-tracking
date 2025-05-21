##
# Workers
class Tempest::Worker < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  acts_as_paranoid
  stampable optional: true

  belongs_to :project, class_name: '::Project'
  # -- Scope methods start --
  scope :query, lambda { |query|
    where("workers.arguments ILIKE :query
OR workers.name ILIKE :query
OR workers.status ILIKE :query", query: "%#{query}%")
  }

  # -- Scope methods end --

  # -- Sort methods start --

  ##
  # +SortOption+ Sorts by name
  # @!scope class
  # @return (Sort Option)
  sort_option :name, lambda {
    order('UPPER(name)')
  }
  # -- Sort methods end --

  # -- Instance methods start --
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
