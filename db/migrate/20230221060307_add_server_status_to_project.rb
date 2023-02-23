class AddServerStatusToProject < ActiveRecord::Migration[6.1]
  def change
    add_column :projects, :server_status, :string
  end
end
