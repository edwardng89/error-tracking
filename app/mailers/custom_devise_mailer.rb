##
# Custom Mailer to override Devise and use our Dynamic Email Templates and liquid tokens
class CustomDeviseMailer < Devise::Mailer
  layout :choose_layout # should come from ApplicationMailer for consistency

  ##
  # Devise Confirmation Instructions Override
  # @param record User
  # @param token String
  # @param opts Hash
  def confirmation_instructions(record, token, opts={})
    @user = record
    @user = @user.becomes(User) if @user.present? # Make sure it works for User
    if Setting.first&.email_verification.present?
      @template = Setting.first.email_verification
      @no_layout = @template.template_type == 'template_editor' # Avoid layout wrapper if Mosaico
      template_subject = @template.subject.presence || @template.name
      subject = Liquid::Template.parse(template_subject.gsub(//, ''))
      # Sender should be a common method elsewhere, potentially Setting should fallback to mailer default too
      sender = @template.from_email.presence || Setting.first.sender_address
      mail(@user, to: @user.email, from: sender, subject: subject.render('user' => @user),
           template_path: 'user_mailer', template_name: 'common')
    else # Otherwise revert back to using the default Devise email
      action = :confirmation_instructions
      initialize_from_record(record)
      @email = @user
      mail(@user, to: @user.email, from: Setting.first.sender_address, subject: subject_for(action),
           template_path: 'devise/mailer', template_name: action)
    end
  end

  ##
  # Devise Reset Password Instructions Override
  # @param record User
  # @param token String
  # @param opts Hash
  def reset_password_instructions(record, token, opts={})
    @user = record
    @user = @user.becomes(User) if @user.present? # Make sure it works for User
    if Setting.first&.lost_password_email.present?
      @template = Setting.first.lost_password_email
      @no_layout = @template.template_type == 'template_editor' # Avoid layout wrapper if Mosaico
      template_subject = @template.subject.presence || @template.name
      subject = Liquid::Template.parse(template_subject.gsub(//, ''))
      sender = @template.from_email.presence || Setting.first.sender_address
      mail(@user, to: @user.email, from: sender, subject: subject.render('user' => @user),
           template_path: 'user_mailer', template_name: 'common')
    else # Otherwise revert back to using the default Devise email
      action = :reset_password_instructions
      initialize_from_record(record)
      @email = @user
      mail(@user, to: @user.email, from: Setting.first.sender_address, subject: subject_for(action),
           template_path: 'devise/mailer', template_name: action)
    end
  end
end
