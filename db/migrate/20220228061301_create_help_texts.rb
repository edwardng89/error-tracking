class CreateHelpTexts < ActiveRecord::Migration[6.1]
  def change
    create_table :help_texts do |t|
      t.userstamps
      t.datetime :deleted_at
      t.boolean :active
      t.text :content
      t.references :help_text, null: false, foreign_key: true
      t.string :name
      t.text :token

      t.timestamps
    end
  end
end
