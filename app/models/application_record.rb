class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true
  include UserSortable
  include ActiveModel::Dirty

  include ClassyEnum::ActiveRecord

  attr_accessor :alt_list
end
