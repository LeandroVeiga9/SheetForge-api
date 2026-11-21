Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Autenticação (JWT)
  namespace :auth do
    post "register", to: "registrations#create"
    post "login",    to: "sessions#create"
    post "refresh",  to: "tokens#refresh"
    delete "logout", to: "sessions#destroy"
  end

  # Usuário autenticado atual
  get "me", to: "me#show"

  # Dados de regras (somente leitura)
  resources :races, only: %i[index show]
  resources :classes, only: %i[index show] do
    resources :subclasses, only: %i[index show], controller: "subclasses"
  end
  resources :spells, only: %i[index show]
  resources :skills, only: %i[index show]
  resources :alignments, only: %i[index show]
  resources :backgrounds, only: %i[index show]
  resources :feats, only: %i[index show]
  resources :features, only: %i[index show]
  resources :equipments, only: %i[index show]
  resources :languages, only: %i[index]
  resources :proficiencies, only: %i[index]

  # Personagens do usuário autenticado
  resources :characters, only: %i[index show create update destroy] do
    member do
      # Estado da ficha (Prioridade 2): HP atual/temp, death saves.
      patch "state", to: "characters#update_state"
      # Descanso curto/longo: recupera recursos de classe e espaços de magia.
      post "rest", to: "characters#rest"
    end
    # Inventário editável durante a campanha.
    resources :items, only: %i[create update destroy], controller: "character_items"
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
