class AddTimeoutsToProject < ActiveRecord::Migration[6.1]
  def change
    add_column :projects, :total_timeout, :integer
    add_column :projects, :connect_timeout, :integer
  end
end
