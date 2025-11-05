class CreateNotifications < ActiveRecord::Migration[6.1]
  def change
    create_table :notifications do |t|
      t.userstamps
      t.datetime :deleted_at
      t.integer :application_error_id
      t.string :notify_email
      t.integer :project_id
      t.string :severity

      t.timestamps
    end
    add_index :notifications, :application_error_id
    add_index :notifications, :project_id
  end
end
