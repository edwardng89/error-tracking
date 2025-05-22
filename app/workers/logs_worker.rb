require 'sidekiq-scheduler'

##
# Worker to delete logs older than 3 months
class LogsWorker
  include Sidekiq::Worker

  def perform
    WorkerLog.older_than_three_months.delete_all
  end
end