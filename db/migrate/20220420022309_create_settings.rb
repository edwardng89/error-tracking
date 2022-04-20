class CreateSettings < ActiveRecord::Migration[6.1]
  def change
    create_table :settings do |t|
      t.userstamps
      t.datetime :deleted_at
      t.string :email_footer
      t.string :email_header
      t.text :email_signature
      t.integer :email_template_id
      t.string :sender_address

      t.timestamps
    end
    add_index :settings, :email_template_id
  end
end
