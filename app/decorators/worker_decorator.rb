class WorkerDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
            application: application,
      applications: applications,
      arguments: arguments,
      created: created,
      created_at: created_at,
      creator: creator,
      deleter: deleter,
      last_run: last_run,
      name: name,
      next_run: next_run,
      status: status,
      updated: updated,
      updated_at: updated_at,
      updater: updater,
# Columns End
    }
  end

end
