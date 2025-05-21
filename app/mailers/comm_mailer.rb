##
# Mailer for { Comm }
class CommMailer < ApplicationMailer
  ##
  # Common Letter mail method
  # @param comm_id (Integer) The ID of the Comm object
  # @param comm_template_id (Integer) The ID of the Email Template object
  # @param trigger_id Integer - Trigger ID TODO implement triggers out of builder
  # @param additional_attachments Hash - Attachments to be linked to the Comm
  def common_mail(comm_id, comm_template_id = nil, trigger_id = nil, additional_attachments = nil)
    return unless comm_id.present?

    @comm = Comm.includes(:user, :comm_template).find(comm_id)
    @user = @comm.recipient.present? ? @comm.recipient : @comm.user

    # Should this check for active?
    @template = comm_template_id.present? ? CommTemplate.find(comm_template_id) : @comm.comm_template
    @no_layout = @template.email_style == 'template_editor' # Avoid layout wrapper if Mosaico
    template_subject = @template.email_subject.presence || @template.name
    subject = Liquid::Template.parse(template_subject.gsub(//, ''))
    sender = @template.email_from.presence || Setting.first.sender_address # Need to test this case
    template_reply = @template.email_reply_to.presence || Setting.first.sender_address
    reply = Liquid::Template.parse(template_reply.gsub(//, ''))

    if @comm.respond_to?(:attachment) && @comm.attachment.present?
      attachments[@comm.attachment.identifier.to_s] = File.read(URI.parse(@comm.attachment.url).open)
    end

    handle_additional_attachments(additional_attachments)

    direct = @template.direct_to
    if direct.present?
      receivers = direct.receiver(@comm)
      receivers = receivers&.email unless receivers.is_a?(Array)
    else
      receivers = @user&.email
    end

    mail(@comm, to: receivers, from: sender, comm: @comm,
                subject: subject.render('comm' => @comm),
                comm_trigger_id: trigger_id,
                reply_to: reply.render('comm' => @comm))
  end

  ##
  # Send CommTraffic email
  # @param comm_traffic_id (Integer)
  # @param additional_attachments (Object [])
  def send_traffic(comm_traffic_id, additional_attachments = [])
    @traffic = CommTraffic.find_by(id: comm_traffic_id)
    sender = Setting.first.sender_address

    handle_additional_attachments(additional_attachments)
    mail(to: @traffic.to_data.email, from: sender, subject: @traffic.subject, reply_to: sender)
  end

  ##
  # Set attachments object with additional attachments
  # @param add_attachments Hash - { id, class_name, attribute }
  def handle_additional_attachments(add_attachments)
    return nil unless add_attachments.present?

    add_attachments.each do |additional_attachment|
      next unless additional_attachment['class_name'].present? &&
                  additional_attachment['id'].present? &&
                  additional_attachment['attribute'].present?

      class_name = additional_attachment['class_name'].constantize
      object = class_name.find(additional_attachment['id'])
      attribute = additional_attachment['attribute']

      file = object.send(attribute)

      attachments[file.identifier.to_s] = File.read(URI.parse(file.url)&.open) if file.present?
    end
  end

  ##
  # Resends an Email based on the content of the Communication Record
  # @param record_id Integer - CommunicationRecord ID to resent
  def resend_email(record_id)
    @comm = Comm.find(record_id)
    @user = @comm.user
    @template = @comm.comm_template
    template_subject = @template.email_subject.presence || @template.name
    subject = Liquid::Template.parse(template_subject.gsub(//, ''))
    sender = @template.email_from.presence || Setting.first.sender_address

    mail(@user, to: @user.email, from: sender, subject: subject) do |format|
      format.html { render(layout: false) } # no layout is used
    end
  end
end
