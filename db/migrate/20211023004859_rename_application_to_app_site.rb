class RenameApplicationToAppSite < ActiveRecord::Migration[5.2]
  def change
    rename_table :applications, :projects
    rename_column :workers, :application_id, :project_id
    remove_column :workers, :applications_id
  end
end
