class UpdateExistingDatabase030320231725 < ActiveRecord::Migration[6.1]
  def change
    add_column :projects, :server_status, :string
    add_column :projects, :issue_email_last_sent_at, :datetime
    add_column :projects, :application_hash, :string
    add_column :projects, :sidekiq_hash, :string
    rename_column :projects, :issue_last_sent_at, :issue_email_last_sent_at
  end
end
