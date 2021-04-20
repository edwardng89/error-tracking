class AddDefaultValueToEmailTemplateAttributes < ActiveRecord::Migration[5.2]
  def change
change_column :email_templates, :active, :boolean, default: true  end
end
