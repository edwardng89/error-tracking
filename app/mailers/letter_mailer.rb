##
# Mailer for { letter }
class LetterMailer < ApplicationMailer
  ##
  # Common Letter mail method
  # @param letter (Letter)
  # @param email_template (EmailTemplate)
  # @param trigger Integer - Trigger ID TODO implement triggers out of builder
  def common_mail(letter, email_template = nil, trigger = nil)
    return unless letter.present?

    @letter = letter
    @user = @letter.user
    @template = email_template.present? ? email_template : letter.email_template
    @no_layout = @template.template_type == 'template_editor' # Avoid layout wrapper if Mosaico
    template_subject = @template.subject.presence || @template.name
    subject = Liquid::Template.parse(template_subject.gsub(//, ''))
    sender = @template.from_email.presence || Setting.first.sender_address # Need to test this case

    mail(@user, to: @user.email, from: sender, letter: @letter,
                subject: subject.render('letter' => @letter), trigger: trigger, reply_to: sender)
  end

  ##
  # Resends an Email based on the content of the Communication Record
  # @param record_id Integer - CommunicationRecord ID to resent
  def resend_email(record_id)
    @letter = Letter.find(record_id)
    @user = @letter.user
    @template = @letter.email_template
    template_subject = @template.subject.presence || @template.name
    subject = Liquid::Template.parse(template_subject.gsub(//, ''))
    sender = @template.from_email.presence || Setting.first.sender_address

    mail(@user, to: @user.email, from: sender, subject: subject) do |format|
      format.html { render(layout: false) } # no layout is used
    end
  end
end
