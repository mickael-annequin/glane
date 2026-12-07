require "rails_helper"

RSpec.describe "Messages", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(email: "test@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot", phone: "0400000002") }
  let(:donor) { User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005") }
  let(:other) { User.create!(email: "panier@example.com", password: "password", name: "Le Panier Partagé", address: "12 rue de la République, Lyon", phone: "0400000001") }
  let(:conversation) { Conversation.create!(user_a: user, user_b: donor) }

  def send_message(conversation, content)
    post conversation_messages_path(conversation), params: { message: { content: content } }
  end

  before { sign_in user }

  it "sends a message in my conversation" do
    expect { send_message(conversation, "Bonjour, les pommes sont encore là ?") }.to change(conversation.messages, :count).by(1)
    expect(Message.last).to have_attributes(user: user, content: "Bonjour, les pommes sont encore là ?")
    expect(response).to redirect_to(conversation_path(conversation))
  end

  it "does not send a message in a conversation I am not part of" do
    not_mine = Conversation.create!(user_a: donor, user_b: other)
    expect { send_message(not_mine, "Bonjour") }.not_to change(Message, :count)
    expect(response).to have_http_status(:not_found)
  end

  it "does not create an empty message" do
    expect { send_message(conversation, "") }.not_to change(Message, :count)
    expect(response).to have_http_status(422)
  end
end
