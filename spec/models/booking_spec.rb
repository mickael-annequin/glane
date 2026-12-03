require "rails_helper"

RSpec.describe Booking, type: :model do
  let(:donor) { User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005") }
  let(:user) { User.create!(email: "test@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot", phone: "0400000002") }
  let(:post) do
    Post.create!(name: "Pommes", category: "🍇 Fruits et légumes", quantity: 12, unit: "kg",
                 limit_date: Date.current + 5, user: donor)
  end
  let(:booking) { Booking.new(quantity: 6, collect_date: Date.current + 1, user: user, post: post) }

  it "is valid with all its required attributes" do
    expect(booking).to be_valid
  end

  it "is listed in the bookings of its user" do
    booking.save!
    expect(user.bookings).to include(booking)
  end

  [nil, 0, -1, 1.5, 13].each do |value|
    it "is invalid when quantity is #{value.inspect}" do
      booking.quantity = value
      booking.valid?
      expect(booking.errors[:quantity]).not_to be_empty
    end
  end

  it "is valid when it takes everything that is left" do
    booking.quantity = 12
    expect(booking).to be_valid
  end

  it "is invalid when other bookings leave too little" do
    Booking.create!(quantity: 7, collect_date: Date.current, user: user, post: post)
    expect(booking).not_to be_valid
  end

  it "does not count its own quantity on update" do
    booking.save!
    booking.quantity = 12
    expect(booking).to be_valid
  end

  it "is invalid without a collect_date" do
    booking.collect_date = nil
    expect(booking).not_to be_valid
  end

  it "is invalid with a collect_date in the past" do
    booking.collect_date = Date.yesterday
    expect(booking).not_to be_valid
  end

  it "is valid with a collect_date in the past when it is done" do
    booking.assign_attributes(collect_date: Date.yesterday, done: true)
    expect(booking).to be_valid
  end

  it "is valid on the limit_date of the post" do
    booking.collect_date = post.limit_date
    expect(booking).to be_valid
  end

  it "is invalid after the limit_date of the post" do
    booking.collect_date = post.limit_date + 1
    expect(booking).not_to be_valid
  end

  it "is valid when the collect_date is an opening day of the donor" do
    donor.update!(opening_days: [booking.collect_date.wday])
    expect(booking).to be_valid
  end

  it "is invalid when the collect_date is a closing day of the donor" do
    open_day = (booking.collect_date.wday + 1) % 7
    donor.update!(opening_days: [open_day])
    booking.valid?
    expect(booking.errors[:collect_date]).to include("La date est en dehors des jours d'ouverture.")
  end

  it "is valid when the donor has not ticked any opening day" do
    donor.update!(opening_days: [])
    expect(booking).to be_valid
  end
end
