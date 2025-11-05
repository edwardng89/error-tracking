class UpdateExistingDatabase051120251151 < ActiveRecord::Migration[6.1]
  def change
    add_column :projects, :consecutive_failures, :boolean
    add_column :projects, :customer_mail, :string
    add_column :projects, :leader_mail, :string
    add_column :projects, :last_errors_reviewed_at, :datetime
  end
end
