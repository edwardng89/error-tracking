class CommunicationRecordDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
            body: body,
      communication_recordable_id: communication_recordable_id,
      communication_recordable_type: communication_recordable_type,
      created: created,
      created_at: created_at,
      creator: creator,
      deleter: deleter,
      from: from,
      received_at: received_at,
      sent_at: sent_at,
      subject: subject,
      to: to,
      updated: updated,
      updated_at: updated_at,
      updater: updater,
# Columns End
    }
  end

end
