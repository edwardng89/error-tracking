class AddIssueEmailLastSentAtToProject < ActiveRecord::Migration[6.1]
  def change
    add_column :projects, :issue_email_last_sent_at, :datetime
  end
end
