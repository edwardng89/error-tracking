##
# Routes for Custom
module CustomRoutes
  def self.extended(router)
    router.instance_exec do
      # Insert Custom Routes here
      require 'sidekiq/web'
      require 'sidekiq-scheduler/web'

      authenticate :user, lambda { |u| u.role.super_user? } do
        mount Sidekiq::Web => '/sidekiq'
      end
    end
  end
end
