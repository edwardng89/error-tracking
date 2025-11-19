class AddLeaderMailSentAtToApplicationErrors < ActiveRecord::Migration[6.1]
  def change
    add_column :application_errors, :leader_mail_sent_at, :datetime
  end
end
