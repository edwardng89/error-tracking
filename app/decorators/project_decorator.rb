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

  ##
  # Take passed in label and status and generate an HTML friendly <tr> tag with appropriate
  # status class.
  # @param label (String)
  # @param status (String)
  # @return (String)
  def status_row(label, status)
    status_class = 'ok' if ['ONLINE', 'STARTED', 'ALL OK'].include?(status)
    status_class = 'notok' if ['OFFLINE', 'STOPPED', 'FAILING'].include?(status)

    "<tr><td>#{label}</td><td class=\"status-#{status_class}\">#{status}</td></tr>".html_safe
  end

  ##
  # Take passed in label and status and generate an HTML friendly <tr> tag with appropriate
  # status class by comparing application and sidekiq git hash values.
  # @param label (String)
  # @param status (String)
  # @return (String)
  def git_row(label, status)
    status_class = 'notok'
    status_class = 'ok' if application_hash == sidekiq_hash

    "<tr><td>#{label}</td><td class=\"status-#{status_class}\">#{status}</td></tr>".html_safe
  end
end
