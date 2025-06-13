class AddConsecutiveFailuresToProject < ActiveRecord::Migration[6.1]
  def change
    add_column :projects, :consecutive_failures, :integer, default: 0
  end
end
