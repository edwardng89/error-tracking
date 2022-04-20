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
  # Checks the status of the projects vs sidekiq git hash, sidekiq status, and worker statuses to
  # return a consolidated status.
  # @return [String]
  def status
    git_ok = application_hash == sidekiq_hash
    sidekiq_ok = sidekiq_status == 'running'
    workers_ok = workers.pluck(:status).uniq[0] == 'OK'

    git_ok && sidekiq_ok && workers_ok ? 'ALL OK' : 'FAILING'
  end
end
