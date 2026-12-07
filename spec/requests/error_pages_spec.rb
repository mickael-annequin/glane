require "rails_helper"

RSpec.describe "Error pages", type: :request do
  it "shows the 404 page in French with a link to the posts" do
    get "/404.html"
    expect(response.body).to include("Page introuvable")
    expect(response.body).to include('href="/"')
  end

  it "shows the 500 page in French with a link to the posts" do
    get "/500.html"
    expect(response.body).to include("Oups, une erreur est survenue")
    expect(response.body).to include('href="/"')
  end
end
