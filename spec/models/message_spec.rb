require "rails_helper"

RSpec.describe Message, type: :model do
  let(:escale) { User.create!(email: "test@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot", phone: "0400000002") }
  let(:jardins) { User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005") }
  let(:conversation) { Conversation.create!(user_a: escale, user_b: jardins) }

  it "is invalid without content" do
    message = Message.new(content: "", conversation: conversation, user: escale)
    message.valid?
    expect(message.errors[:content]).not_to be_empty
  end
end
