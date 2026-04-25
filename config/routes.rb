Rails.application.routes.draw do
  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "auth/sign_up", to: "auth/registrations#create"
      post "auth/sign_in", to: "auth/sessions#create"

      resources :invoices do
        collection do
          post :import_xml
        end
      end

      get  "dashboard/summary", to: "dashboard#summary"
      resources :monthly_reports, only: %i[index create]
    end
  end

  mount Rswag::Api::Engine => "/api-docs"
  mount Rswag::Ui::Engine => "/api-docs"
end
