##
# Mailer for { Test Emails }
class TestEmailMailer < ApplicationMailer
  ##
  # Sends out the Test email to the passed addresses
  # @param email_id[Integer]
  # @param subject[String]
  # @param address[String]
  def test_email(email_id, subject, address = nil)
    @template = EmailTemplate.find(email_id)
    @user = User.first.becomes(User) # FIXME: Should improve this with selector
    @comm = @user.comms.new(comm_template: @template)
    @no_layout = @template.email_style == 'template_editor' # Avoid layout wrapper if Mosaico
    template_subject = subject || @template.email_subject.presence || @template.name
    subject = Liquid::Template.parse(template_subject.gsub(//, ''))
    sender = @template.email_from.presence || Setting.first.sender_address
    mail(from: sender, to: address.presence, subject: subject.render('comm' => @comm),
         template_path: 'letter_mailer', template_name: 'common_mail', reply_to: sender)
  end
end
