class RenameApplicationToProject < ActiveRecord::Migration[6.1]
  def change
    rename_column :workers, :application_id, :project_id
    rename_index :workers, :ix_workers_on_application_id, :ix_workers_on_project_id
  end
end
