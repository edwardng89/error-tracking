class CreateHelpTexts < ActiveRecord::Migration[6.1]
  def change
    create_table :help_texts do |t|
      t.userstamps
      t.datetime :deleted_at
      t.boolean :active
      t.text :content
      t.integer :help_text_id
      t.string :name
      t.text :token

      t.timestamps
    end
    add_index :help_texts, :help_text_id
  end
end
