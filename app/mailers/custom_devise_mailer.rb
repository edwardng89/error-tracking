##
# Custom Mailer to override Devise and use our Dynamic Email Templates and liquid tokens
class CustomDeviseMailer < Devise::Mailer
  default bcc: 'catchall@mindvision.com.au'

  private

  # Fetch the first Tempest::Setting safely
  def app_setting
    Tempest::Setting.first
  rescue
    nil
  end

  # Fallback sender email
  def sender_email
    app_setting&.sender_address || 'no-reply@mindvision.com.au'
  end

  public

  ##
  # Devise Confirmation Instructions Override
  # @param record User
  # @param token String
  # @param opts Hash
  def confirmation_instructions(record, _token, _opts = {})
    @user = record
    @user = @user.becomes(User) if @user.present? # Make sure it works for User
    setting = app_setting

    if setting&.email_verification.present?
      @template = setting.email_verification
      @no_layout = @template.email_style == 'template_editor' # Avoid layout wrapper if Mosaico
      template_subject = @template.email_subject.presence || @template.name
      subject = Liquid::Template.parse(template_subject.gsub(//, ''))
      sender = @template.email_from.presence || sender_email

      @comm = @user.comms.create(comm_template: @template)
      mail(
        to: @user.email,
        from: sender,
        subject: subject.render('comm' => @comm),
        template_path: 'comm_mailer',
        template_name: 'common_mail',
        reply_to: sender_email
      )
    else
      # Default Devise mail
      action = :confirmation_instructions
      initialize_from_record(record)
      @email = @user
      mail(
        to: @user.email,
        from: sender_email,
        subject: subject_for(action),
        template_path: 'devise/mailer',
        template_name: action,
        reply_to: sender_email
      )
    end
  end

  ##
  # Devise Reset Password Instructions Override
  # @param record User
  # @param token String
  # @param opts Hash
  def reset_password_instructions(record, _token, _opts = {})
    @user = record
    @user = @user.becomes(User) if @user.present? # Make sure it works for User
    setting = app_setting

    if setting&.lost_password_email.present?
      @template = setting.lost_password_email
      @no_layout = @template.email_style == 'template_editor' # Avoid layout wrapper if Mosaico
      template_subject = @template.email_subject.presence || @template.name
      subject = Liquid::Template.parse(template_subject.gsub(//, ''))
      sender = @template.email_from.presence || sender_email

      @comm = @user.comms.create(comm_template: @template)
      mail(
        to: @user.email,
        from: sender,
        subject: subject.render('comm' => @comm),
        template_path: 'comm_mailer',
        template_name: 'common_mail',
        reply_to: sender_email
      )
    else
      # Default Devise mail
      action = :reset_password_instructions
      initialize_from_record(record)
      @email = @user
      mail(
        to: @user.email,
        from: sender_email,
        subject: subject_for(action),
        template_path: 'devise/mailer',
        template_name: action,
        reply_to: sender_email
      )
    end
  end

  ##
  # Devise Invitation Instructions Override
  # @param record User
  # @param token String
  # @param opts Hash
  def invitation_instructions(record, _token, _opts = {})
    @user = record
    @user = @user.becomes(User) if @user.present? # Make sure it works for User
    setting = app_setting

    if setting&.new_user.present?
      @template = setting.new_user
      @no_layout = @template.email_style == 'template_editor' # Avoid layout wrapper if Mosaico
      template_subject = @template.email_subject.presence || @template.name
      subject = Liquid::Template.parse(template_subject.gsub(//, ''))
      sender = @template.email_from.presence || sender_email

      @comm = @user.comms.create(comm_template: @template)
      mail(
        to: @user.email,
        from: sender,
        subject: subject.render('comm' => @comm),
        template_path: 'comm_mailer',
        template_name: 'common_mail',
        reply_to: sender_email
      )
    else
      # Default Devise mail
      action = :invitation_instructions
      initialize_from_record(record)
      @email = @user
      mail(
        to: @user.email,
        from: sender_email,
        subject: subject_for(action),
        template_path: 'devise/mailer',
        template_name: action,
        reply_to: sender_email
      )
    end
  end
end
