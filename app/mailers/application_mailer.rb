##
# Mailer that all other mailers inherit from
class ApplicationMailer < ActionMailer::Base
  default from: Setting.last&.sender_address&.presence || 'errors@mindvision.com.au'

  default bcc: 'catchall@mindvision.com.au'

  ##
  # If communication_recordable is passed then we create a communication record.
  def mail(communication_recordable = {}, headers = nil, &block)
    unless headers
      headers = communication_recordable
      communication_recordable = nil
    end
    headers ||= {}
    communication_record = nil

    recipient = if communication_recordable.recipient.present?
                  communication_recordable.recipient
                else
                  communication_recordable.user
                end

    if recipient.try(:comm_traffics)

      # Call all the procs (if any)
      default_values = {}
      self.class.default.each do |k, v|
        default_values[k] = v.is_a?(Proc) ? instance_eval(&v) : v
      end

      # FIXME: adding the below from ActionMailer.mail meant that multipart emails went through as text/plain
      # headers = headers.reverse_merge(default_values)
      # Handle the defaults we know should be safe
      headers[:from] ||= default_values[:from]
      headers[:to] ||= default_values[:to]
      headers[:subject] ||= default_values[:subject]
      headers[:subject] ||= default_i18n_subject # Backup for not having a subject (from mail method)

      communication_record = recipient.comm_traffics.create!(
        to: (headers[:to].respond_to?(:join) ? headers[:to].join(',') : headers[:to]),
        from: headers[:from],
        subject: headers[:subject],
        body: headers[:body].presence,
        sent_at: Time.now,
        source_comm: communication_recordable
      )

      headers.merge!(
        'X-COMMUNICATION-SOURCE' => 'Watchdog',
        'X-COMMUNICATION-ID' => communication_record.id
      )
    end

    super(headers, &block)

    communication_record.update!(body: message.html_part.body.decoded) if communication_record
  end
end
