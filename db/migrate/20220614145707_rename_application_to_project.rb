class RenameApplicationToProject < ActiveRecord::Migration[6.1]
  def change
    rename_column :workers, :application_id, :project_id
  end
end
