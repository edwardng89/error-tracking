class AddDefaultValueToApplicationErrorAttributes < ActiveRecord::Migration[6.1]
  def change
    change_column :application_errors, :occurrences_count, :integer, default: 0
  end
end
