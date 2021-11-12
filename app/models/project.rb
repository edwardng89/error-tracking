##
# Name of external application
class Project < ApplicationRecord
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

  ##
  # Returns a scope of active {Project}s
  scope :active, -> { where(active: true) }

  scope :query,
        lambda { |query|
          where(
            'projects.name ILIKE :query
OR projects.watchdog_token ILIKE :query',
            query: "%#{query}%"
          )
        }

  # -- Scope methods end --

  # -- Sort methods start --
  # -- Sort methods end --

  # -- Instance methods start --
  alias_attribute :to_s, :name

  ##
  # Handles request to project/application to sync a snapshot of the current worker statuses
  # and the overall sidekiq status of the application.
  def retrieve_sidekiq_worker_status
    http = Curl.get(status_url) do |http|
      http.headers['Authorization'] = "Token #{watchdog_token}"
      http.ssl_verify_host = false
      http.ssl_verify_peer = false
    end

    json = JSON.parse(http.body_str)

    update!(application_hash: json['application_hash'], sidekiq_hash: json['sidekiq_hash'],
      sidekiq_status: json['sidekiq_status'].downcase)

    workers.destroy_all
    json['worker_status'].each do |w|
      workers.create!(name: w['worker'], arguments: w['args'], last_run: w['last_run'],
        next_run: w['next_run'], status: w['status'])
    end
  end
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
