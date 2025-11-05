class IssueMailer < ApplicationMailer
  ##
  # Send an issue report email for failing project
  # @param project [Project]
  # @param to_address [Array] An array of emails
  # @return [nil]
  def issue_email(project, to_address='errors@mindvision.com.au')
    @project = project

    mail(to: to_address, from: 'noreply@mindvision.com.au',
      subject: "ISSUE!!! - Watchdog Application Status: #{Date.current}")
  end
end
