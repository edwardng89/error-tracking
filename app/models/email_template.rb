##
# Email Template Feature Model
class EmailTemplate < ApplicationRecord
  include RailsSortable::Model
  set_sortable :sort_order
  acts_as_paranoid
  stampable optional: true
  validates_uniqueness_of :token, conditions: -> { where(active: true) }
  validates_presence_of :name
  # -- Scope methods start --
  scope :query,
        lambda { |query|
          where(
            'email_templates.from_email ILIKE :query
OR email_templates.name ILIKE :query
OR email_templates.subject ILIKE :query
OR email_templates.template_type ILIKE :query
OR email_templates.token ILIKE :query',
            query: "%#{query}%"
          )
        }

  ##
  # @!scope class
  # Show active template only
  # @return (Scope)
  scope :active_template, -> { where(active: true) }

  ##
  # @!scope class
  # Filter based on active status
  # @param status (Boolean) status param

  # @return (Scope)
  scope :filter_active, ->(status) { where(active: status) }

  ##
  # @!scope class
  # Filter to search using keyword
  # @param keyword (String) keyword param

  # @return (Scope)
  scope :filter_search,
        ->(keyword) { where('name ILIKE :keyword', keyword: "%#{keyword}%") }
  # -- Scope methods end --

  # -- Sort methods start --

  ##
  # +SortOption+ Sort by sort_order
  # @!scope class
  # @return (Sort Option)
  sort_option :sort_order, -> { order('(email_templates.sort_order)') }
  # -- Sort methods end --

  humanize :active, boolean: true
  # -- Instance methods start --

  alias_attribute :to_s, :token
  # -- Instance methods end --

  # -- Class methods start --
  # -- Class methods end --

  # FIXME: Update to use a single private def and indent below
  # -- Private methods start --
  # -- Private methods end --
  has_one :mosaico_project, class_name: 'Mosaico::Project', dependent: :destroy

  validates_presence_of :mosaico_project, if: -> { content.blank? }, on: :update
  validates_presence_of :content, if: -> { mosaico_project.blank? }, on: :update
  validates_inclusion_of :template_type, in: %w[template_editor simple_editor]
  validates_presence_of :name
end
