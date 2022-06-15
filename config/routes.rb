Rails.application.routes.draw do
 extend CustomRoutes
mount Mosaico::Engine => '/mosaico'
resources :email_templates do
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

          patch '/destroy_uploads', to: 'application#destroy_uploads', as: :destroy_uploads 

          get 'dashboard/index'
  get 'dashboard/index'
  devise_for :users, skip: :registrations, controllers: { sessions: 'sessions' }
  resources :email_headers, only: :show
  resources :email_footers, only: :show
resources :workers, shallow: true

  resources :users, shallow: true do
    member do
      get :reset_password
    end
  end

resources :settings, shallow: true
resources :projects, shallow: true  do


resources :workers, shallow: true

end

resources :help_texts, shallow: true  do


 collection do 
  
 post :save_help_modal_attributes
 
 end


end

resources :email_templates, shallow: true 
resources :communication_records, shallow: true 
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
