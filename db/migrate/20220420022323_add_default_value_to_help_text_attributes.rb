class AddDefaultValueToHelpTextAttributes < ActiveRecord::Migration[6.1]
  def change
    change_column :help_texts, :active, :boolean, default: true
  end
end
