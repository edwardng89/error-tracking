class AddDefaultValueToProjectAttributes < ActiveRecord::Migration[6.1]
  def change
    change_column :projects, :active, :boolean, default: true
  end
end
