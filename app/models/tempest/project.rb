##
# Name of external application
class Tempest::Project < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  include ClassyEnum::ActiveRecord
  classy_enum_attr :sidekiq_status, class_name: 'SidekiqStatus', allow_blank: true,
                                    allow_nil: true

  classy_enum_attr :server_status, class_name: 'ServerStatus', allow_blank: true,
                                   allow_nil: true

  acts_as_paranoid
  stampable optional: true

  has_many :application_errors, class_name: '::ApplicationError', dependent: :restrict_with_error

  has_many :notifications, class_name: '::Notification', dependent: :restrict_with_error

  has_many :worker_logs, class_name: '::WorkerLog', dependent: :restrict_with_error

  has_many :workers, class_name: '::Worker'
  accepts_nested_attributes_for :application_errors
  accepts_nested_attributes_for :notifications
  accepts_nested_attributes_for :worker_logs
  accepts_nested_attributes_for :workers
  # -- Scope methods start --
  scope :query, lambda { |query|
    where("projects.application_hash ILIKE :query
OR projects.customer_mail ILIKE :query
OR projects.leader_mail ILIKE :query
OR projects.name ILIKE :query
OR projects.sidekiq_hash ILIKE :query
OR projects.status_url ILIKE :query
OR projects.watchdog_token ILIKE :query", query: "%#{query}%")
  }

  ##
  # @!scope class
  # Returns a scope of active {Project}s
  # @return (Scope)
  scope :active, lambda {
    where(active: true)
  }

  ##
  # @!scope class
  # Finds {Project}s by name or watchdog_token
  # @param query (String) Passed in query string
  # @return (Scope)
  scope :query, lambda { |query|
    where('projects.name ILIKE :query OR projects.watchdog_token ILIKE :query', query: "%#{query}%")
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

  humanize :active, boolean: true
  humanize :consecutive_failures, boolean: true
  # -- Instance methods start --

  ##
  # Check if number of failures exceeds the maximum allowed
  # @return (boolean)
  def failure_persisted?
    max_failures = ENV['MAX_ALLOWED_FAILURES']&.to_i || 1
    consecutive_failures > max_failures
  end

  ##
  # Checks the status of the projects vs sidekiq git hash, sidekiq status, worker statuses, and server status.
  # And create Log record if issue detected.
  #
  def issue_detected
    git_ok = application_hash == sidekiq_hash
    sidekiq_ok = sidekiq_status == 'started'
    server_ok = server_status == 'online'

    not_ok_workers = workers.where(status: 'NOT OK')
    workers_ok = not_ok_workers.empty?

    issue_detected = !git_ok || !sidekiq_ok || !workers_ok || !server_ok

    if issue_detected
      worker_logs.create(application_git: application_hash,
                         server_status: server_status,
                         sidekiq_git: sidekiq_hash,
                         sidekiq_status: sidekiq_status,
                         overall_project_status: 'FAILING',
                         message: "Issue Detected - #{Time.zone.now}\n" \
                           "Failing Workers: #{not_ok_workers.pluck(:name).join(', ')}")
    end

    issue_detected
  end

  alias_attribute :to_s, :name

  ##
  # Executes a Curl command to relevant applications to retrieve and update their sidekiq status
  # and status of each worker. Create Logs for each worker status.
  def retrieve_sidekiq_worker_status
    workers.map(&:really_destroy!)

    connect_timeout = self.connect_timeout.presence || ENV['CONNECT_TIMEOUT']&.to_i
    total_timeout = self.total_timeout.presence || ENV['TOTAL_TIMEOUT']&.to_i

    # can use http.verbose = true to debug when running locally
    http = Curl.get(status_url) do |http|
      http.headers['Authorization'] = "Token #{watchdog_token}"
      http.ssl_verify_host = false
      http.ssl_verify_peer = false
      http.connect_timeout = connect_timeout
      http.timeout = total_timeout
    end

    json = JSON.parse(http.body_str)

    # Update project with result. And reset failure counter.
    update!(consecutive_failures: 0,
            application_hash: json['application_hash'],
            server_status: 'online',
            sidekiq_hash: json['sidekiq_hash'],
            sidekiq_status: json['sidekiq_status'].downcase)

    json['worker_status'].each do |w|
      worker_logs.create(application_git: json['application_hash'],
                         server_status: 'online',
                         sidekiq_git: json['sidekiq_hash'],
                         sidekiq_status: json['sidekiq_status'].downcase,
                         worker_name: w['worker'],
                         arguments: w['args'],
                         last_run: w['last_run'],
                         next_run: w['next_run'],
                         worker_status: w['status'])

      workers.create!(name: w['worker'], arguments: w['args'], last_run: w['last_run'], next_run: w['next_run'],
                      status: w['status'])
    end
  rescue Curl::Err::HostResolutionError,
         Curl::Err::ConnectionFailedError,
         Curl::Err::GotNothingError => e

    # These errors mean server is unreachable or unresponsive
    # Increment Consecutive Failures number
    increment!(:consecutive_failures)

    worker_logs.create(
      server_status: 'offline',
      overall_project_status: 'FAILING',
      message: "Issue Detected - Attempt #{consecutive_failures} - #{Time.zone.now}\n
#{e.class}: #{e.message}"
    )

    update!(server_status: 'offline')
  rescue StandardError => e
    # Any other error, JSON, token, etc.

    worker_logs.create(
      server_status: 'unknown',
      overall_project_status: 'FAILING',
      message: "Unexpected error - #{Time.zone.now}\n#{e.class}: #{e.message}"
    )
  end
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
