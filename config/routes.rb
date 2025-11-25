Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API Routes - Gateway de Pagamento (Versionada)
  namespace :api do
    namespace :v1 do
      # Rotas de Pagamentos
      resources :payments, only: [:index, :show, :create, :update] do
        member do
          get :status
          post :cancel
          post :refund
        end
      end

      # Rotas de Clientes
      resources :clients, only: [:index, :show, :create, :update, :destroy] do
        member do
          get :payments
          get :products
        end
      end

      # Rotas de Produtos
      resources :products, only: [:index, :show, :create, :update, :destroy] do
        member do
          get :payments
          get :clients
        end
      end

      # Rotas de Assinaturas
      resources :subscriptions, only: [:index, :show, :create, :update] do
        member do
          post :cancel
          post :pause
          post :resume
          post :charge
        end
        collection do
          get :due_today
          get :overdue
        end
      end

      # Rotas de Webhooks
      post 'webhooks/pagarme', to: 'webhooks#pagarme'
      post 'webhooks/asaas', to: 'webhooks#asaas'
    end
  end

  # Rotas simplificadas (sem namespace) para facilitar acesso
  resources :payments, only: [:index, :show, :create, :update] do
    member do
      get :status
      post :cancel
      post :refund
    end
  end

  resources :clients, only: [:index, :show, :create, :update, :destroy] do
    member do
      get :payments
      get :products
    end
  end

  resources :products, only: [:index, :show, :create, :update, :destroy] do
    member do
      get :payments
      get :clients
    end
  end

  resources :subscriptions, only: [:index, :show, :create, :update] do
    member do
      post :cancel
      post :pause
      post :resume
      post :charge
    end
    collection do
      get :due_today
      get :overdue
    end
  end

  # Webhooks
  post 'webhooks/pagarme', to: 'webhooks#pagarme'
  post 'webhooks/asaas', to: 'webhooks#asaas'

  # Defines the root path route ("/")
  root "payments#index"
end
