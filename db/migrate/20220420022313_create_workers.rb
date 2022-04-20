class CreateWorkers < ActiveRecord::Migration[6.1]
  def change
    create_table :workers do |t|
      t.userstamps
      t.datetime :deleted_at
      t.integer :application_id
      t.string :arguments
      t.datetime :last_run
      t.string :name
      t.datetime :next_run
      t.string :status

      t.timestamps
    end
    add_index :workers, :application_id
  end
end
