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

  ##
  # Checks the project if issue detected to return a stringified status.
  # @return [String]
  def status
    issue_detected? ? 'FAILING' : 'ALL OK'
  end
end
