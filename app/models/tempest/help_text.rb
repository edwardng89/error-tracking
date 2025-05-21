##
# Help Texts are used throughout the system so users with appropriate
#     privileges can write documentation based on controller actions for other users.
class Tempest::HelpText < ApplicationRecord
  # -- Additional custom code start --
  # -- Additional custom code end --
  acts_as_paranoid
  stampable optional: true
  validates_uniqueness_of :token, conditions: -> { where(active: true) }, case_sensitive: true
  validates_presence_of :name
  validates_length_of :name, maximum: 80
  validates_presence_of :content

  has_many :children, class_name: '::HelpText'

  belongs_to :parent, foreign_key: 'parent_id', class_name: '::HelpText', optional: true
  accepts_nested_attributes_for :children
  # -- Scope methods start --
  scope :query, lambda { |query|
    where('help_texts.name ILIKE :query', query: "%#{query}%")
  }

  ##
  # @!scope class
  # Scope that filters {HelpText} records by active status.
  # @param status (Boolean) status boolean
  # @return (Scope)
  scope :by_status, lambda { |status|
    where(active: status)
  }

  ##
  # @!scope class
  # Scope that returns {HelpText} records with no parent.
  # @return (Scope)
  scope :top_level, lambda {
    where(parent_id: nil)
  }
  # -- Scope methods end --

  # -- Sort methods start --
  # -- Sort methods end --

  humanize :active, boolean: true

  after_save :parameterize_token
  # -- Instance methods start --

  alias_attribute :to_s, :name

  ##
  # Ensures the token is valid in a URL string by parameterizing it
  def parameterize_token
    self.token = token.parameterize
  end
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
end
