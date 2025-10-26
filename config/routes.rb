Rails.application.routes.draw do
  resources :restaurants
  resources :menu_items
  resources :menus

  post '/import', to: 'importer#create'

  get "up" => "rails/health#show", as: :rails_health_check
end
