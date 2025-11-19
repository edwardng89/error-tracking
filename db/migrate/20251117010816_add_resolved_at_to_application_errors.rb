class AddResolvedAtToApplicationErrors < ActiveRecord::Migration[6.1]
  def change
    add_column :application_errors, :resolved_at, :datetime
  end
end
