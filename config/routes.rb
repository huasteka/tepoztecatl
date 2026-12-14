Rails.application.routes.draw do
  get "/", to: redirect("/index.html")

  scope :api do
    resources :storages
    post "storages/:parent_id/add", to: "storages#create_child"
    resources :measure_units, :items

    scope "operations/stocks", controller: :operations do
      get :history
      post :deposit
      post :withdraw
      post :transfer
      post ":stock_id/set_minimum", action: :set_minimum_stock
    end
  end

  match "*path", to: "application#routing_error", via: :all
end
