class CreateApplications < ActiveRecord::Migration[5.2]
  def change
    create_table :applications do |t|
      t.userstamps
      t.datetime :deleted_at
      t.string :name
      t.string :sidekiq_status
      t.string :watchdog_token

      t.timestamps
    end
  end
end
