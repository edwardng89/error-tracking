class CreateSettings < ActiveRecord::Migration[5.2]
  def change
    create_table :settings do |t|
      t.userstamps
      t.datetime :deleted_at
      t.string :email_footer
      t.string :email_header
      t.text :email_signature
      t.references :email_template, foreign_key: true
      t.string :sender_address

      t.timestamps
    end
  end
end
