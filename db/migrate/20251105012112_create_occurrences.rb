class CreateOccurrences < ActiveRecord::Migration[6.1]
  def change
    create_table :occurrences do |t|
      t.userstamps
      t.datetime :deleted_at
      t.integer :application_error_id
      t.string :environment
      t.datetime :occurred_at

      t.timestamps
    end
    add_index :occurrences, :application_error_id
  end
end
