##
# Mailer for { User }
class UserMailer < ApplicationMailer

  ##
  # Resends an Email based on the content of the Communication Record
  # @param record_id Integer - CommunicationRecord ID to resent
  def resend_email(record_id)
    @communication_record = CommunicationRecord.find(record_id)
    @user = @communication_record.communication_recordable
    mail(@user, to: @user.email, from: @communication_record.from,
         subject: @communication_record.subject) do |format|
      format.html { render(layout: false) } # no layout is used
    end
  end

  private
    ##
    # Common User mail method
    # @param user (User)
    # @param email_template (EmailTemplate)
    # @param trigger Integer - Trigger ID TODO implement triggers out of builder
    def common_mail(user, email_template, trigger = nil)
      return unless user.present? && email_template.present?
      @user = user
      @template = email_template
      @no_layout = @template.template_type == 'template_editor' # Avoid layout wrapper if Mosaico
      template_subject = @template.subject.presence || @template.name
      subject = Liquid::Template.parse(template_subject.gsub(//, ''))
      sender = @template.from_email.presence || Setting.first.sender_address # Need to test this case
      mail(@user, to: @user.email, from: sender,
        subject: subject.render('user' => @user),
        template_path: 'user_mailer', template_name: 'common', trigger: trigger, reply_to: sender)
    end
end
