Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }

   devise_scope :user do
    get "users/change_password", to: "users/registrations#edit_password", as: :change_password
  end

  root to: "posts#index"
  resources :posts, only: [:index, :new, :create, :show, :edit, :update, :destroy] do
    get :my_posts, on: :collection
    resources :bookings, only: [:new, :create]
  end
  resources :bookings, only: [:index, :show, :edit, :update, :destroy]
  get "bookings/:id/confirmation", to: "bookings#confirmation", as: :booking_confirmation

  resources :bookings, only: [] do
    member do
      patch :mark_as_done
      patch :mark_as_not_done
    end
  end

  resources :contacts, only: [:new, :create]

  resources :conversations, only: [:new, :create, :show, :index] do
    resources :messages, only: [:create]
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
