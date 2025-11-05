require 'sidekiq-scheduler'

##
# Worker for checking the delivery of emails through CommunicationRecords
class CommunicationRecordWorker
  include Sidekiq::Worker

  def perform
    # Transient servers should not be sending emails to handle - any com records should come from
    # production backups
    return unless Rails.env.production?
    return if ENV['TRANSIENT'] == 'true'

    begin
      # Need to set up this connection for NET::IMAP to be able to open it's own connection
      Mail::IMAP.new(
        address: 'smtp1.mindvision.com.au',
        user_name: 'catchall@mindvision.com.au',
        password: ENV['EMAIL_CATCHALL_PASSWORD']
      )

      application_name       = ENV['APPLICATION_NAME']
      mail_server_controller = Net::IMAP.new('smtp1.mindvision.com.au')
      mail_server_controller
        .authenticate('LOGIN', 'catchall@mindvision.com.au', ENV['EMAIL_CATCHALL_PASSWORD'])
      mail_server_controller.select('INBOX')
      begin
        mail_server_controller.create(application_name)
      rescue StandardError
        true
      end

      # Find the most recent email based on total count in the inbox
      total_mail  = mail_server_controller.search(['ALL']).count
      start_range = total_mail - 100
      start_range = 1 if start_range <= 0
      end_range   = total_mail >= 1 ? total_mail : 1

      # Set which attr we want to retrieve from the mail server for each mail record,
      # NOTE: data may need to be massaged to be more usable
      recent_mail = mail_server_controller
                    .fetch(start_range..end_range, ['UID', 'BODY[HEADER.FIELDS (SUBJECT)]',
                                                    'BODY[HEADER.FIELDS (X-COMMUNICATION-ID)]',
                                                    'BODY[HEADER.FIELDS (X-COMMUNICATION-SOURCE)]'])

      recent_mail.each do |mail|
        communication_source = mail.attr['BODY[HEADER.FIELDS (X-COMMUNICATION-SOURCE)]']
                                   &.gsub('X-COMMUNICATION-SOURCE:', '')&.strip&.gsub(' ', '')

        # ENV Variable string does not maintain case with this check so downcase to match on name
        next unless communication_source.to_s.downcase == application_name.to_s.downcase

        communication_id     = mail.attr['BODY[HEADER.FIELDS (X-COMMUNICATION-ID)]'].tr('^0-9', '')
        communication_record = CommunicationRecord.find_by(id: communication_id.to_i)

        next unless communication_record

        communication_record.touch(:received_at) if communication_record.received_at.nil?

        # Copy the record to the application folder on webserver & mark it for deletion
        mail_server_controller.uid_copy(mail.attr['UID'], application_name)
        mail_server_controller.uid_store(mail.attr['UID'], '+FLAGS', [:Deleted])
      end

      # Remove any mail flagged to be deleted
      mail_server_controller.expunge
    ensure
      # Ensure that we have disconnected from the mailserver to prevent too many open connection from any
      # IP
      begin
        mail_server_controller.logout
      rescue StandardError
        true
      end
      begin
        mail_server_controller.disconnect
      rescue StandardError
        true
      end
    end
    nil
  end
end
