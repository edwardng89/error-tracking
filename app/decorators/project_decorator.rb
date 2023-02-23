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
  # Checks the status of the projects vs sidekiq git hash, sidekiq status, worker statuses, and
  # server status to return a consolidated status.
  # @return [String]
  def status
    git_ok = application_hash == sidekiq_hash
    sidekiq_ok = sidekiq_status == 'started'
    workers_ok = workers.pluck(:status).exclude?('NOT OK')
    server_ok = server_status == 'online'

    git_ok && sidekiq_ok && workers_ok && server_ok ? 'ALL OK' : 'FAILING'
  end
end
