require "rails_helper"

RSpec.describe "Registrations", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:structure_params) do
    {
      name: "Les Restos du Quartier",
      address: "12 rue de la Paix, Paris",
      phone: "0102030405",
      opening: "Lun–Ven 9h–18h"
    }
  end

  it "saves the structure information on sign up" do
    post user_registration_path, params: {
      user: structure_params.merge(
        email: "asso@example.com",
        password: "secret123",
        password_confirmation: "secret123"
      )
    }

    user = User.find_by(email: "asso@example.com")
    expect(user).to have_attributes(structure_params)
  end

  it "updates the structure information" do
    user = User.create!(structure_params.merge(email: "asso@example.com", password: "secret123"))
    sign_in user

    put user_registration_path, params: {
      user: { name: "Nouveau nom", phone: "0607080910", current_password: "secret123" }
    }

    expect(user.reload).to have_attributes(name: "Nouveau nom", phone: "0607080910")
  end

  it "attaches a logo from Mon compte" do
    user = User.create!(structure_params.merge(email: "asso@example.com", password: "secret123"))
    sign_in user

    put user_registration_path, params: {
      user: { logo: fixture_file_upload("photo.png", "image/png"), current_password: "secret123" }
    }

    expect(user.reload.logo).to be_attached
  end
end
