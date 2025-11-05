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
    where(sidekiq_status: status&.downcase)
  }

  ##
  # @!scope class
  # Filter by Worker Status
  # @param status (String) Status
  # @return (Scope)
  scope :by_worker_status, lambda { |status|
    where(worker_status: status)
  }

  ##
  # @!scope class
  # Date from
  # @param date (Date) date
  # @return (Scope)
  scope :date_from, lambda { |date|
    where(created_at: date..)
  }

  ##
  # @!scope class
  # Date To
  # @param date (Date) date
  # @return (Scope)
  scope :date_to, lambda { |date|
    where(created_at: ..date)
  }

  ##
  # @!scope class
  # Logs older than 3 months
  # @return (Scope)
  scope :older_than_three_months, lambda {
    where(created_at: ..3.months.ago)
  }
  # -- Scope methods end --

  # -- Sort methods start --

  ##
  # +SortOption+ Ordering by Created

  # @!scope class
  # @return (Sort Option)
  sort_option :by_created, lambda {
    order(created_at: :desc)
  }
  # -- Sort methods end --

  # -- Instance methods start --

  ##
  # Return boolean to check if it is failed
  # @return (boolean)
  def is_failing?
    failure_values = ['offline', 'failing', 'stopped', 'not ok']
    [server_status, sidekiq_status, worker_status, overall_project_status].any? do |status|
      failure_values.include?(status.to_s.downcase)
    end
  end
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
