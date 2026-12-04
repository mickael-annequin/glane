require "rails_helper"

RSpec.describe User, type: :model do
  def build_user(attributes = {})
    User.new({
      email: "asso@example.com",
      password: "secret123",
      name: "Les Restos du Quartier",
      address: "12 rue de la Paix, Paris",
      phone: "0102030405",
      opening: "Lun–Ven 9h–18h"
    }.merge(attributes))
  end

  it "is valid with a name, an address and a phone" do
    expect(build_user).to be_valid
  end

  it "is invalid without a name" do
    expect(build_user(name: nil)).not_to be_valid
  end

  it "is invalid without an address" do
    expect(build_user(address: nil)).not_to be_valid
  end

  it "is invalid without a phone" do
    expect(build_user(phone: nil)).not_to be_valid
  end

  it "has many bookings" do
    user = build_user
    user.save!
    giver = build_user(email: "giver@example.com")
    giver.save!
    post = Post.create!(name: "Pommes", category: "🍇 Fruits et légumes", quantity: 12, unit: "kg", limit_date: Date.current, user: giver)
    booking = Booking.create!(quantity: 3, collect_date: Date.current, user: user, post: post)
    expect(user.bookings).to eq([booking])
  end

  it "is valid without opening hours" do
    expect(build_user(opening: nil)).to be_valid
  end

  describe "#initials" do
    it "returns the initials of the first two words of the structure name" do
      expect(build_user(name: "Le Brin de blé").initials).to eq("LB")
    end

    it "uses the email when the structure has no name" do
      expect(build_user(name: nil, email: "contact@example.com").initials).to eq("C")
    end
  end
end
