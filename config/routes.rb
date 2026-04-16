# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  devise_for :users, controllers: { registrations: "users/registrations" }

  constraints(Constraints::SubdomainAccountConstraint) do
    root "dashboard#show", as: :tenant_subdomain_root
    get "dashboard", to: "dashboard#show", as: :tenant_subdomain_dashboard
  end

  constraints(Constraints::AccountSlugConstraint) do
    scope "/:account_slug" do
      get "magic_check_in/:token", to: "magic_check_in_responses#show", as: :magic_check_in
      patch "magic_check_in/:token", to: "magic_check_in_responses#update"

      get "join/:token", to: "client_invitation_acceptances#show", as: :client_invitation
      patch "join/:token", to: "client_invitation_acceptances#update"

      root "dashboard#show", as: :tenant_path_root
      get "dashboard", to: "dashboard#show", as: :tenant_dashboard
      get "hey", to: "hey#show", as: :hey
      patch "hey/pings/:id", to: "hey/pings#update", as: :hey_ping
      get "search", to: "search#index", as: :search
      resources :pings, only: [:index, :new, :create, :show] do
        resources :ping_messages, only: [:create], path: "messages"
      end
      resources :projects, except: [:destroy] do
        resource :client_invitation, only: [:new, :create], module: :projects
        member do
          patch :archive
          get :tool_card
          get :mentionable_users
          get :schedule, to: "schedules#show"
        end
        resources :events, only: [:index, :new, :create, :update, :destroy]
        resources :check_in_responses, only: [:edit, :update]
        resources :check_ins do
          resources :rounds, only: [:show], controller: "check_in_rounds"
        end
        resources :messages do
          resources :comments, only: [:create]
        end
        post "reactions/toggle", to: "reactions#toggle", as: :toggle_reaction
        resource :chat, only: [:show] do
          get :older, on: :member
          resources :chat_messages, only: [:create]
        end
        resources :todo_lists, only: [:index, :create] do
          collection do
            patch :reorder
          end
          resources :hill_chart_points, only: [:create]
          resources :todos, only: [:show, :new, :create, :update, :destroy] do
            collection do
              patch :reorder
            end
            member do
              patch :toggle
            end
          end
        end
        namespace :docs do
          get "/", to: "workspace#show", as: :workspace
          post "tree/sync", to: "tree#sync", as: :tree_sync
          resources :folders, only: [:create, :update, :destroy]
          resources :documents, only: [:show, :new, :create, :update, :destroy] do
            resources :doc_versions, only: [:index, :show] do
              member do
                post :restore
              end
            end
          end
          resources :project_files, only: [:create, :update, :destroy]
        end
      end
    end
  end

  root "home#index"
end
