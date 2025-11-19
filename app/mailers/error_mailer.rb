class ErrorMailer < ApplicationMailer
  default from: "watchdog@mindvision.com"

  def project_error_alert(project, error)
    @project = project
    @error   = error

    mail(
      to: project.leader_mail,
      subject: "[Watchdog] New error detected in #{project.name}"
    )
  end
end
