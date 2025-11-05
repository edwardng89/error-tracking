class CreateErrorReviews < ActiveRecord::Migration[6.1]
  def change
    create_table :error_reviews do |t|
      t.userstamps
      t.datetime :deleted_at
      t.integer :application_error_id
      t.integer :duration_time
      t.datetime :ended_at
      t.datetime :started_at
      t.integer :user_id
      t.integer :user_id_id

      t.timestamps
    end
    add_index :error_reviews, :application_error_id
    add_index :error_reviews, :user_id
    add_index :error_reviews, :user_id_id
  end
end
