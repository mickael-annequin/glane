require "rails_helper"

RSpec.describe "Contacts", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(email: "test@example.com", password: "password", name: "Le Panier Partagé", address: "12 rue de la République, Lyon", phone: "0400000001") }

  # The mailer reads ENV.fetch("CONTACT_EMAIL"): we give it a fake address so the test does not need the .env file
  before do
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with("CONTACT_EMAIL").and_return("team@example.com")
  end

  context "when signed out" do
    it "redirects the form to the login page" do
      get new_contact_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when signed in" do
    before { sign_in user }

    it "displays the form" do
      get new_contact_path
      expect(response.body).to include("Nous contacter", "Votre message")
    end

    it "sends one email when the message is filled in" do
      expect { post contacts_path, params: { contact: { message: "Bonjour !" } } }
        .to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it "redirects to the posts after sending the message" do
      post contacts_path, params: { contact: { message: "Bonjour !" } }
      expect(response).to redirect_to(posts_path)
    end

    it "does not send an email when the message is empty" do
      expect { post contacts_path, params: { contact: { message: "" } } }
        .not_to change { ActionMailer::Base.deliveries.count }
    end

    it "displays the form again with a 422 when the message is empty" do
      post contacts_path, params: { contact: { message: "" } }
      expect(response).to have_http_status(422)
    end
  end
end
