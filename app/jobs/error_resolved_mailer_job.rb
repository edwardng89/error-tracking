class ErrorResolvedMailerJob < ApplicationJob
  queue_as :default

  def perform(project_id, error_id)
    error = ApplicationError.unscoped.find(error_id)
    project = Project.find(project_id)

    return if error.resolved_at.blank?                      # only send resolved
    return if error.issue_email_last_sent_at.present?       # prevent duplicate
    return if project.customer_mail.blank?

    ClientMailer.error_solved(project, error).deliver_now

    error.update_column(:issue_email_last_sent_at, Time.current)
  end
end
