Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  namespace :api do
    get  "teacher/lessons",         to: "teacher_lessons#index"
    get  "teacher/lessons/:id/qr",  to: "teacher_lessons#qr"
    get "teacher/lessons/:lesson_id/marks",
    to: "teacher_lessons#marks"
    get  "demo/clock",              to: "demo#clock"
    post "demo/advance",            to: "demo#advance"
    post "demo/reset",              to: "demo#reset"
    post   "session", to: "sessions#create"
    delete "session", to: "sessions#destroy"
    resource :device, only: :create
    resources :marks, only: :create
    namespace :teacher do
    get "lessons/:lesson_id/qr",
      to: "lesson_qr#show",
      as: :lesson_qr
    end
  end
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
