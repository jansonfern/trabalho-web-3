Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # Authentication routes
  post '/auth/register', to: 'authentication#register'
  post '/auth/login', to: 'authentication#login'
  get '/auth/me', to: 'authentication#me'

  # RESTful routes
  resources :users, only: [:index, :show, :create, :update, :destroy]
  resources :products, only: [:index, :show, :create, :update, :destroy] do
    member do
      post :approve
      post :reject
    end
  end
  resources :orders, only: [:index, :show, :create, :update, :destroy] do
    member do
      post :approve
      post :reject
      post :complete
    end
  end
  resources :comments, only: [:index, :show, :create, :update, :destroy]
  resources :notifications, only: [:index, :show] do
    member do
      patch :mark_as_read
    end
    collection do
      patch :mark_all_as_read
    end
  end
end
