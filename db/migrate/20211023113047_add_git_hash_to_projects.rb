class AddGitHashToProjects < ActiveRecord::Migration[5.2]
  def change
    add_column :projects, :application_hash, :string
    add_column :projects, :sidekiq_hash, :string
  end
end
