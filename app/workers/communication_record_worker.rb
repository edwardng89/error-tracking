##
# Worker for checking the delivery of emails through CommunicationRecords
require 'sidekiq-scheduler'

class CommunicationRecordWorker
  include Sidekiq::Worker

  def perform
    mail_server = Mail::IMAP.new(
      address: 'smtp1.mindvision.com.au',
      user_name: 'catchall@mindvision.com.au',
      password: ENV['EMAIL_CATCHALL_PASSWORD'],
    )

    begin
      # TODO: @grant figure out how to delete mail
      mail_server.last(count: 100).each do |mail|
        if mail.header['X-COMMUNICATION-SOURCE'].try(:value) == 'Free Scout Fun'
          communication_record = CommunicationRecord.find_by(id: mail.header['X-COMMUNICATION-ID'].value.to_i)

          if communication_record && communication_record.received_at.nil?
            communication_record.touch(:received_at)
          end
        end
      end
    rescue Net::IMAP::BadResponseError # Puts error incase need to track down why, often local without creds
      p '*** Could not contact mail server to check email received ***'
    end

    nil
  end
end
