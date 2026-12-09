require "rails_helper"

RSpec.describe Conversation, type: :model do
  let(:escale) { User.create!(email: "test@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot", phone: "0400000002") }
  let(:jardins) { User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005") }
  let(:panier) { User.create!(email: "panier@example.com", password: "password", name: "Le Panier Partagé", address: "12 rue de la République, Lyon", phone: "0400000001") }

  it "is valid between two different structures" do
    expect(Conversation.new(user_a: escale, user_b: jardins)).to be_valid
  end

  it "is invalid with the same structure as user_a and user_b" do
    conversation = Conversation.new(user_a: escale, user_b: escale)
    conversation.valid?
    expect(conversation.errors[:user_b]).not_to be_empty
  end

  describe "#other_user" do
    let(:conversation) { Conversation.create!(user_a: escale, user_b: jardins) }

    it "returns user_b when given user_a" do
      expect(conversation.other_user(escale)).to eq(jardins)
    end

    it "returns user_a when given user_b" do
      expect(conversation.other_user(jardins)).to eq(escale)
    end
  end

  describe "#unread_for?" do
    let(:conversation) { Conversation.create!(user_a: escale, user_b: jardins) }

    it "is true when the other structure wrote a message I haven't read" do
      conversation.messages.create!(user: jardins, content: "Bonjour !")
      expect(conversation.unread_for?(escale)).to be(true)
    end

    it "is false when the unread message was written by me" do
      conversation.messages.create!(user: escale, content: "Bonjour !")
      expect(conversation.unread_for?(escale)).to be(false)
    end

    it "is false when the message has been read" do
      conversation.messages.create!(user: jardins, content: "Bonjour !", read_at: Time.current)
      expect(conversation.unread_for?(escale)).to be(false)
    end
  end

  describe ".involving" do
    let!(:as_user_a) { Conversation.create!(user_a: escale, user_b: jardins) }
    let!(:as_user_b) { Conversation.create!(user_a: panier, user_b: escale) }
    let!(:without_escale) { Conversation.create!(user_a: jardins, user_b: panier) }

    it "returns the conversations where the structure is user_a or user_b" do
      expect(Conversation.involving(escale)).to contain_exactly(as_user_a, as_user_b)
    end

    it "does not return the conversations of other structures" do
      expect(Conversation.involving(escale)).not_to include(without_escale)
    end
  end
end
