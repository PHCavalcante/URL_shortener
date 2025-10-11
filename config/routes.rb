Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  resources :urls, except: [:show] # index, new, create, edit, update, destroy
  get '/:short_code', to: 'redirects#show', as: :short

  # rota opcional para analytics: /:short_code/stats
  get '/:short_code/stats', to: 'urls#stats', as: :url_stats

  # Defines the root path route ("/")
  root "urls#index"
end
