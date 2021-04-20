##
# Name of external application
class Application < ApplicationRecord
  include ClassyEnum::ActiveRecord
  classy_enum_attr :sidekiq_status,
                   class_name: 'SidekiqStatus',
                   allow_blank: true,
                   allow_nil: true

  acts_as_paranoid
  stampable optional: true

  has_many :workers
  accepts_nested_attributes_for :workers
  # -- Scope methods start --
  scope :query,
        lambda { |query|
          where(
            'applications.name ILIKE :query
OR applications.watchdog_token ILIKE :query',
            query: "%#{query}%"
          )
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
