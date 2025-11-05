class CreateApplicationErrors < ActiveRecord::Migration[6.1]
  def change
    create_table :application_errors do |t|
      t.userstamps
      t.datetime :deleted_at
      t.integer :error_category_id
      t.datetime :first_occurrence_at
      t.string :grouped_error
      t.datetime :last_occurrence_at
      t.text :message
      t.datetime :notified_at
      t.integer :occurrences_count
      t.string :omega_task_id
      t.integer :project_id
      t.string :severity
      t.integer :user_id

      t.timestamps
    end
    add_index :application_errors, :error_category_id
    add_index :application_errors, :project_id
    add_index :application_errors, :user_id
  end
end
