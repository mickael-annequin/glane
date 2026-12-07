require "rails_helper"

RSpec.describe "Conversations", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(email: "test@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot", phone: "0400000002") }
  let(:donor) { User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005") }
  let(:other) { User.create!(email: "panier@example.com", password: "password", name: "Le Panier Partagé", address: "12 rue de la République, Lyon", phone: "0400000001") }

  before { sign_in user }

  describe "GET /conversations" do
    it "lists my conversations" do
      Conversation.create!(user_a: user, user_b: donor)
      get conversations_path
      expect(response.body).to include("Les Jardins")
    end
  end

  describe "GET /conversations/:id" do
    it "returns a 404 for a conversation I am not part of" do
      conversation = Conversation.create!(user_a: donor, user_b: other)
      get conversation_path(conversation)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /conversations" do
    it "redirects to the existing conversation when I am user_a" do
      existing = Conversation.create!(user_a: user, user_b: donor)
      expect { post conversations_path, params: { conversation: { user_b_id: donor.id } } }.not_to change(Conversation, :count)
      expect(response).to redirect_to(conversation_path(existing))
    end

    it "redirects to the existing conversation when I am user_b" do
      existing = Conversation.create!(user_a: donor, user_b: user)
      expect { post conversations_path, params: { conversation: { user_b_id: donor.id } } }.not_to change(Conversation, :count)
      expect(response).to redirect_to(conversation_path(existing))
    end
  end
end
