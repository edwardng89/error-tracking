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
    @letter = @user.letters.create(template: @template)
    @no_layout = @template.template_type == 'template_editor' # Avoid layout wrapper if Mosaico
    template_subject = subject || @template.subject.presence || @template.name
    subject = Liquid::Template.parse(template_subject.gsub(//, ''))
    sender = @template.from_email.presence || Setting.first.sender_address
    mail(from: sender, to: address.presence, subject: subject.render('letter' => @letter),
         template_path: 'letter_mailer', template_name: 'common_mail', reply_to: sender)
  end
end
