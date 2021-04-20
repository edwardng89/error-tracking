Rails.application.routes.draw do
 extend CustomRoutes
mount Mosaico::Engine => '/mosaico'
          # NOTE: Uncomment this if mvi deployment is used
          # if Rails.env.production?
          #   mount MviDeployment::Engine => '/deployment'
          # end
get :status, to: 'public#status'
root to: 'dashboard#index'
  get 'dashboard/index'
  devise_for :users, skip: :registrations, controllers: { sessions: 'sessions' }
  resources :email_headers, only: :show
  resources :email_footers, only: :show
  resources :communication_records
  resources :help_texts
  resources :email_templates
  resources :settings
    resources :users do
    member do
      get :reset_password
    end
  end

  resources :workers
  resources :applications do
 resources :workers 
end

  # For details on the DSL available within this file, see http://guides.rubyonrails.org/routing.html
end
