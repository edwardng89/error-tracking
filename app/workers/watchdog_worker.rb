require 'sidekiq-scheduler'

##
# Worker to send daily email of current status of all active Projects
class WatchdogWorker
  include Sidekiq::Worker

  def perform
    SidekiqStatusMailer.status_email.deliver
  end
end
