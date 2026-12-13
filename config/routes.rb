Rails.application.routes.draw do
  # Health check used by load balancers and uptime monitors.
  get "up" => "rails/health#show", as: :rails_health_check

  root "flights#index"
  resources :flights, only: :index
  resources :bookings, only: %i[ new create show ]
end
