##
# Tracks all errors and exceptions received from the project’s applications.
class Tempest::ApplicationError < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  include ClassyEnum::ActiveRecord
  classy_enum_attr :severity, class_name: 'Severity', allow_blank: true,
                              allow_nil: true

  acts_as_paranoid
  stampable optional: true

  belongs_to :error_category, class_name: '::ErrorCategory', optional: true

  has_many :error_reviews, class_name: '::ErrorReview', dependent: :restrict_with_error

  has_many :notifications, class_name: '::Notification', dependent: :restrict_with_error

  has_many :occurrences, class_name: '::Occurrences', dependent: :restrict_with_error

  belongs_to :project, class_name: '::Project', optional: true

  belongs_to :user, class_name: '::User', optional: true
  accepts_nested_attributes_for :error_reviews
  accepts_nested_attributes_for :notifications
  accepts_nested_attributes_for :occurrences
  # -- Scope methods start --
  scope :query, lambda { |query|
    where("application_errors.grouped_error ILIKE :query
OR application_errors.omega_task_id ILIKE :query", query: "%#{query}%")
  }

  ##
  # @!scope class
  # ID of the project used to filter application errors.
  # @param project_id (Integer) ID of the project used to filter application errors
  # @return (Scope)
  scope :by_project, lambda { |_project_id|
    scope :by_project, ->(project_id) { where(project_id: project_id) if project_id.present? }
  }

  ##
  # @!scope class
  # Severity level of the error
  # @param severity (Enum) Severity level of the error
  # @return (Scope)
  scope :by_severity, lambda { |_severity|
    scope :by_severity, ->(severity) { where(severity: severity) if severity.present? }
  }

  ##
  # @!scope class
  # Filters application errors by a specific error status.
  # @param status_id (Integer) ID of the error status used to filter application errors
  # @return (Scope)
  scope :by_status, lambda { |_status_id|
    scope :by_status, ->(status_id) { where(error_status_id: status_id) if status_id.present? }
  }
  # -- Scope methods end --

  # -- Sort methods start --

  ##
  # +SortOption+ Sorts errors by severity level (Critical > Warning > Info).
  # @!scope class
  # @return (Sort Option)
  sort_option :sort_by_severity, lambda {
    scope :sort_by_severity, lambda {
      order(Arel.sql("CASE severity
                    WHEN 'critical' THEN 1
                    WHEN 'warning' THEN 2
                    ELSE 3
                  END ASC"))
    }
  }

  ##
  # SortOption+ Orders application errors by the number of recorded occurrences (highest first)
  # @!scope class
  # @return (Sort Option)
  sort_option :sort_most_occurrences, lambda {
    scope :sort_most_occurrences, -> { order(occurrences_count: :desc) }
  }

  ##
  # SortOption+ Returns all application errors ordered by the most recent occurrence date
  # @!scope class
  # @return (Sort Option)
  sort_option :sort_newest, lambda {
    scope :sort_newest, -> { order(last_occurred_at: :desc) }
  }

  ##
  # +SortOption+ Returns all application errors ordered by the oldest occurrence date
  # @!scope class
  # @return (Sort Option)
  sort_option :sort_oldest, lambda {
    scope :sort_oldest, -> { order(last_occurred_at: :asc) }
  }
  # -- Sort methods end --
  def to_s
    raw = message.to_s

    # 1) Remove HTML tags like <p>...</p>
    text = ActionController::Base.helpers.strip_tags(raw)

    # 2) Turn &#39; &amp; etc. into real characters
    text = CGI.unescapeHTML(text)

    # 3) Tidy spaces (and optionally truncate if you want)
    text.squish
    # or: text.squish.truncate(120)
  end

  def solved?
    # Change this logic to anything you want
    deleted_at.present?
  end

  # -- Instance methods start --
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
