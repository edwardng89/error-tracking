class EmailTemplateDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
      token: token,
            active: active,
      content: content,
      created: created,
      created_at: created_at,
      creator: creator,
      deleter: deleter,
      description: description,
      from_email: from_email,
      name: name,
      sort_order: sort_order,
      subject: subject,
      template_type: template_type,
      updated: updated,
      updated_at: updated_at,
      updater: updater,
# Columns End
    }
  end

end
