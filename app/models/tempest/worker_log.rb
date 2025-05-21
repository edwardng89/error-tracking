##
# Logs of all check attempts
class Tempest::WorkerLog < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  acts_as_paranoid
  stampable optional: true

  belongs_to :project, class_name: '::Project'
  # -- Scope methods start --
  scope :query, lambda { |query|
    where("worker_logs.application_git ILIKE :query
OR worker_logs.arguments ILIKE :query
OR worker_logs.last_run ILIKE :query
OR worker_logs.next_run ILIKE :query
OR worker_logs.overall_project_status ILIKE :query
OR worker_logs.server_status ILIKE :query
OR worker_logs.sidekiq_git ILIKE :query
OR worker_logs.sidekiq_status ILIKE :query
OR worker_logs.worker_name ILIKE :query
OR worker_logs.worker_status ILIKE :query", query: "%#{query}%")
  }

  ##
  # @!scope class
  # Filter by Sidekiq Status
  # @param status (String) Status
  # @return (Scope)
  scope :by_sidekiq_status, lambda { |status|
  }

  ##
  # @!scope class
  # Filter by Worker Status
  # @param status (String) Status
  # @return (Scope)
  scope :by_worker_status, lambda { |status|
  }

  ##
  # @!scope class
  # Date from
  # @return (Scope)
  scope :date_from, lambda {
  }

  ##
  # @!scope class
  # Date To
  # @return (Scope)
  scope :date_to, lambda {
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
