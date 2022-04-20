class ProjectDecorator < ApplicationDecorator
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
      created: created,
      created_at: created_at,
      creator: creator,
      sidekiq_status: sidekiq_status,
      status_url: status_url,
      updated: updated,
      updated_at: updated_at,
      updater: updater,
      watchdog_token: watchdog_token,
# Columns End
    }
  end

end
