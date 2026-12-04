require "rails_helper"

RSpec.describe ContactMailer, type: :mailer do
  let(:user) { User.create!(email: "test@example.com", password: "password", name: "Le Panier Partagé", address: "12 rue de la République, Lyon", phone: "0400000001") }
  let(:mail) { ContactMailer.new_message(user, "Avez-vous encore des pommes ?") }

  # The mailer reads ENV.fetch("CONTACT_EMAIL"): we give it a fake address so the test does not need the .env file
  before do
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with("CONTACT_EMAIL").and_return("team@example.com")
  end

  it "is sent to the team address" do
    expect(mail.to).to eq(["team@example.com"])
  end

  it "replies to the user who wrote the message" do
    expect(mail.reply_to).to eq(["test@example.com"])
  end

  it "has a subject with the name of the user" do
    expect(mail.subject).to eq("[Glane] Nouveau message de Le Panier Partagé")
  end

  it "includes the message in the body" do
    expect(mail.body.encoded).to include("Avez-vous encore des pommes ?")
  end
end
