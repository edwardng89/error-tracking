class LeaderNotifyJob < ApplicationJob
  queue_as :default

  def perform(error_id)
    error = ApplicationError.find(error_id)
    project = error.project

    return if project.leader_mail.blank?
    return if error.leader_mail_sent_at.present?

    ErrorMailer.project_error_alert(project, error).deliver_now
    error.update_column(:leader_mail_sent_at, Time.current)
  end
end
