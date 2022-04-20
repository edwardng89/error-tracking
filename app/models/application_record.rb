class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true
  include UserSortable


  include ClassyEnum::ActiveRecord


  attr_accessor :alt_list
end