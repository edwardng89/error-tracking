class CreateEmailTemplates < ActiveRecord::Migration[5.2]
  def change
    create_table :email_templates do |t|
      t.userstamps
      t.datetime :deleted_at
      t.boolean :active
      t.text :content
      t.text :description
      t.string :from_email
      t.string :name
      t.integer :sort_order
      t.string :subject
      t.string :template_type
      t.string :token

      t.timestamps
    end
  end
end
