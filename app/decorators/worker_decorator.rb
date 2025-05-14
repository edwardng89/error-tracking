class WorkerDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
            project: project,
      projects: projects,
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

  ##
  # Returns the worker status to aid in CSS class styling.
  # If the parent project sidekiq is "stopped" then defaults to 'notok', otherwise 'ok'
  # @return String
  def status
    project.sidekiq_status == 'stopped' ? 'notok' : 'ok'
  end
end
