Rails.application.routes.draw do
  extend CustomRoutes
  mount Mosaico::Engine => '/mosaico'
  resources :comm_templates do
    member do
      post :send_individual
      post :copy_template
      get :mosaico_editor
    end
  end
  # NOTE: Uncomment this if mvi deployment is used
  # if Rails.env.production?
  #   mount MviDeployment::Engine => '/deployment'
  # end
  get :status, to: 'public#status'
  root to: 'dashboard#index'

  get '/cleanup_dropzone_upload', to: 'application#cleanup_dropzone_upload', as: :cleanup_dropzone_upload

  get '/action_modal', to: 'application#action_modal', as: :action_modal

  patch '/destroy_uploads', to: 'application#destroy_uploads', as: :destroy_uploads
  post '/application_errors', to: 'application_errors#create'
  # handle Airbrake-style requests
  post '/api/v3/projects/:project_id/notices', to: 'tempest/application_errors#receive_airbrake'

  get 'dashboard/index'
  devise_for :users, skip: :registrations, controllers: { sessions: 'sessions' }
  resources :application_errors, shallow: true do 
    member do
      patch :mark_as_solved
    end
  end
  resources :communication_records, shallow: true
  resources :email_templates, shallow: true
  resources :error_categories, shallow: true
  resources :error_reviews, shallow: true
  resources :help_texts, shallow: true do
    collection do
      post :save_help_modal_attributes
    end
  end

  resources :notifications, shallow: true
  resources :occurrences, shallow: true
  resources :workers, shallow: true
  resources :worker_logs, shallow: true
  resources :projects, shallow: true do
    resources :workers, shallow: true
    resources :worker_logs, shallow: true
  end

  resources :settings, shallow: true
  resources :users, shallow: true
  # For details on the DSL available within this file, see http://guides.rubyonrails.org/routing.html
end
