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

  it "is valid without a logo" do
    user = build_user
    expect(user.logo).not_to be_attached
    expect(user).to be_valid
  end

  it "can have a logo attached" do
    user = build_user
    user.logo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
    expect(user.tap(&:save!).logo).to be_attached
  end

  describe "#initials" do
    it "returns the initials of the first two words of the structure name" do
      expect(build_user(name: "Le Brin de blé").initials).to eq("LB")
    end

    it "uses the email when the structure has no name" do
      expect(build_user(name: nil, email: "contact@example.com").initials).to eq("C")
    end
  end

  describe "#opening_day_names" do
    it "returns the names of the checked days" do
      user = build_user(opening_days: [1, 3, 6])
      expect(user.opening_day_names).to eq(["Lundi", "Mercredi", "Samedi"])
    end

    it "returns the days from Monday to Sunday even when opening_days is unordered" do
      user = build_user(opening_days: [6, 1, 3])
      expect(user.opening_day_names).to eq(["Lundi", "Mercredi", "Samedi"])
    end

    it "puts Sunday last" do
      user = build_user(opening_days: [0, 1])
      expect(user.opening_day_names).to eq(["Lundi", "Dimanche"])
    end

    it "returns an empty list when no day is checked" do
      user = build_user(opening_days: [])
      expect(user.opening_day_names).to eq([])
    end
  end

  describe "geocoding" do
    it "gets coordinates from the address when saved" do
      user = build_user
      user.save!
      expect([user.latitude, user.longitude]).to eq([48.8566, 2.3522])
    end

    it "does not call the geocoder again when the address does not change" do
      user = build_user
      user.save!
      expect(user).not_to receive(:geocode)
      user.update!(phone: "0607080910")
    end
  end
end
