class AddStatusUrlToApplication < ActiveRecord::Migration[5.2]
  def change
    add_column :applications, :status_url, :string
  end
end
