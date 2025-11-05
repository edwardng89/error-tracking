class CreateErrorCategories < ActiveRecord::Migration[6.1]
  def change
    create_table :error_categories do |t|
      t.userstamps
      t.datetime :deleted_at
      t.string :name

      t.timestamps
    end
  end
end
