class AddIssueEmailLastSentAtToApplicationErrors < ActiveRecord::Migration[6.1]
  def change
    add_column :application_errors, :issue_email_last_sent_at, :datetime
  end
end
