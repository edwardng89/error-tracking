class CreateProjects < ActiveRecord::Migration[6.1]
  def change
    create_table :projects do |t|
      t.userstamps
      t.datetime :deleted_at
      t.boolean :active
      t.string :name
      t.string :sidekiq_status
      t.string :status_url
      t.string :watchdog_token

      t.timestamps
    end
  end
end
