require "rails_helper"

RSpec.describe "Navbar", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) do
    User.create!(email: "escale@example.com", password: "password", name: "Centre d'hébergement L'Escale",
                 address: "45 avenue Berthelot, Lyon", phone: "0400000002")
  end

  before { sign_in user }

  it "stays on one line" do
    get posts_path
    assert_select "nav.navbar-glane .container-fluid.flex-nowrap"
  end

  it "shows the full structure name, cut by the CSS, with the full name on hover" do
    get posts_path
    full_name = "Centre d'hébergement L'Escale"
    assert_select ".navbar-glane-username.text-truncate[title=?]", full_name, text: full_name
  end
end
