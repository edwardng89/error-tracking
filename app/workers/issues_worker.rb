require 'sidekiq-scheduler'

##
# Worker to check for status of any active Projects and send email if issue detected.
# If issue detected, failure is persisted and no email sent for 24 hours, send issue email.
# Else if no issue and we have an email sent time, clear it.
class IssuesWorker
  include Sidekiq::Worker

  def perform
    Project.active.each do |p|
      p.retrieve_sidekiq_worker_status

      if p.issue_detected && (p.issue_email_last_sent_at.nil? || p.issue_email_last_sent_at <= 24.hours.ago)
        if p.failure_persisted?
          IssueMailer.issue_email(p).deliver
          p.update_attribute(:issue_email_last_sent_at, Time.now)
        end
      elsif !p.issue_detected && p.issue_email_last_sent_at.present?
        p.update_attribute(:issue_email_last_sent_at, nil)
      end
    end
  end
end
