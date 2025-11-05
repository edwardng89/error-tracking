class SidekiqStatusMailer < ApplicationMailer
  ##
  # Send an email that lists projects and worker status
  # @param to_address [Array] An array of emails
  # @return [nil]
  def status_email(to_address='errors@mindvision.com.au')
    @projects = Project.active.in_order(:name).includes(:workers)

    mail(to: to_address, from: 'noreply@mindvision.com.au',
      subject: "Watchdog Application Status: #{Date.current}")
  end
end
