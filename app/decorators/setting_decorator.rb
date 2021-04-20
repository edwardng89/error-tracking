class SettingDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
            created: created,
      created_at: created_at,
      creator: creator,
      deleter: deleter,
      email_footer: email_footer,
      email_header: email_header,
      email_signature: email_signature,
      email_template: email_template,
      sender_address: sender_address,
      updated: updated,
      updated_at: updated_at,
      updater: updater,
# Columns End
    }
  end

end
