class CommTrigger < ApplicationRecord
  # If your table has soft delete
  scope :active, ->(value = true) { where(active: value) } rescue nil
end
