class ApplicationDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
      name: name,
            created: created,
      created_at: created_at,
      creator: creator,
      deleter: deleter,
      sidekiq_status: sidekiq_status,
      updated: updated,
      updated_at: updated_at,
      updater: updater,
      watchdog_token: watchdog_token,
# Columns End
    }
  end

end
