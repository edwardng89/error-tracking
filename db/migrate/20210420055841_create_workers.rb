class CreateWorkers < ActiveRecord::Migration[5.2]
  def change
    create_table :workers do |t|
      t.userstamps
      t.datetime :deleted_at
      t.references :application, foreign_key: true
      t.integer :applications_id
      t.string :arguments
      t.datetime :last_run
      t.string :name
      t.datetime :next_run
      t.string :status

      t.timestamps
    end
  end
end
