class HelpTextDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
      name: name,
            active: active,
      content: content,
      created: created,
      created_at: created_at,
      creator: creator,
      deleter: deleter,
      help_text: help_text,
      token: token,
      updated: updated,
      updated_at: updated_at,
      updater: updater,
# Columns End
    }
  end

end
