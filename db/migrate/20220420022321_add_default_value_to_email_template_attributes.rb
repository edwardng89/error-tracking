class AddDefaultValueToEmailTemplateAttributes < ActiveRecord::Migration[6.1]
  def change
    change_column :email_templates, :active, :boolean, default: true
  end
end
