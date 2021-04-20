class AddDefaultValueToHelpTextAttributes < ActiveRecord::Migration[5.2]
  def change
change_column :help_texts, :active, :boolean, default: true  end
end
