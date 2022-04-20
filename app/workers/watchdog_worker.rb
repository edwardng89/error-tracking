require 'sidekiq-scheduler'

##
# Worker to request any updated members from Members Admin
class WatchdogWorker
  include Sidekiq::Worker

  def perform
    Project.active.each do |a|
      a.retrieve_sidekiq_worker_status
    end

    SidekiqStatusMailer.status_email.deliver
  end
end
