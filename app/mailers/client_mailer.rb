class ClientMailer < ApplicationMailer
  default from: "watchdog@mindvision.com"
  
  def error_solved(project, error)
    @project = project
    @error = error

    mail(
      to: project.customer_mail,
      subject: "[#{project.name}] An error has been resolved"
    )
  end
end
