class CreateWorkerLogs < ActiveRecord::Migration[6.1]
  def change
    create_table :worker_logs do |t|
      t.userstamps
      t.datetime :deleted_at
      t.string :application_git
      t.string :arguments
      t.string :last_run
      t.text :message
      t.string :next_run
      t.string :overall_project_status
      t.integer :project_id
      t.string :server_status
      t.string :sidekiq_git
      t.string :sidekiq_status
      t.string :worker_name
      t.string :worker_status

      t.timestamps
    end
    add_index :worker_logs, :project_id
  end
end
