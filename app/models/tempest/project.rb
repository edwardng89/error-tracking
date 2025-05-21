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

  has_many :worker_logs, class_name: '::WorkerLog', dependent: :restrict_with_error

  has_many :workers, class_name: '::Worker'
  accepts_nested_attributes_for :worker_logs
  accepts_nested_attributes_for :workers
  # -- Scope methods start --
  scope :query, lambda { |query|
    where("projects.application_hash ILIKE :query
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
  # -- Instance methods start --

  ##
  # Checks the status of the projects vs sidekiq git hash, sidekiq status, worker statuses, and erver status.
  def issue_detected
    git_ok = application_hash == sidekiq_hash
    sidekiq_ok = sidekiq_status == 'started'
    workers_ok = workers.pluck(:status).exclude?('NOT OK')
    server_ok = server_status == 'online'

    !git_ok || !sidekiq_ok || !workers_ok || !server_ok
  end

  alias_attribute :to_s, :name

  ##
  # Executes a Curl command to relevant applications to retrieve and update their sidekiq status and status of each worker.
  def retrieve_sidekiq_worker_status
    workers.map(&:really_destroy!)

    http = Curl.get(status_url) do |http|
      http.headers['Authorization'] = "Token #{watchdog_token}"
      http.ssl_verify_host = false
      http.ssl_verify_peer = false
    end

    json = JSON.parse(http.body_str)

    update!(application_hash: json['application_hash'], server_status: 'online',
            sidekiq_hash: json['sidekiq_hash'], sidekiq_status: json['sidekiq_status'].downcase)

    json['worker_status'].each do |w|
      workers.create!(name: w['worker'], arguments: w['args'], last_run: w['last_run'], next_run: w['next_run'],
                      status: w['status'])
    end
  rescue Curl::Err::ConnectionFailedError
    update!(server_status: 'offline')
  end
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
