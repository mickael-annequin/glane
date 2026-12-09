require "rails_helper"

RSpec.describe "Distance to the donor", type: :request do
  include Devise::Test::IntegrationHelpers

  # Fake coordinates (no call to Mapbox): the two addresses are about 2.1 km apart
  before do
    Geocoder::Lookup::Test.add_stub("1 place Bellecour, Lyon", [{ "coordinates" => [45.7578, 4.8320] }])
    Geocoder::Lookup::Test.add_stub("5 place Charles Béraudier, Lyon", [{ "coordinates" => [45.7606, 4.8590] }])
  end

  after do
    Geocoder::Lookup::Test.delete_stub("1 place Bellecour, Lyon")
    Geocoder::Lookup::Test.delete_stub("5 place Charles Béraudier, Lyon")
  end

  let(:donor) { User.create!(email: "donor@example.com", password: "password", name: "Le Panier Partagé", address: "1 place Bellecour, Lyon", phone: "0400000001") }
  let(:me) { User.create!(email: "me@example.com", password: "password", name: "L'Escale", address: "5 place Charles Béraudier, Lyon", phone: "0400000002") }
  # "\u00A0" is a non-breaking space (see PostsHelper::NBSP): "à 2,1 km" is never cut across two lines
  let!(:apples) do
    Post.create!(name: "Pommes", category: "🍇 Fruits et légumes", quantity: 12, unit: "kg", limit_date: Date.current, user: donor)
  end

  it "shows the distance on the posts list" do
    sign_in me
    get posts_path
    expect(response.body).to include("à\u00A02,1\u00A0km")
  end

  it "shows the distance on the post page" do
    sign_in me
    get post_path(apples)
    expect(response.body).to include("à\u00A02,1\u00A0km de votre structure")
  end

  it "shows the distance on my booking page" do
    booking = Booking.create!(post: apples, user: me, quantity: 2, collect_date: Date.current)
    sign_in me
    get booking_path(booking)
    expect(response.body).to include("à\u00A02,1\u00A0km de votre structure")
  end

  it "shows the distance on my upcoming booking card" do
    Booking.create!(post: apples, user: me, quantity: 2, collect_date: Date.current)
    sign_in me
    get bookings_path
    expect(response.body).to include("à\u00A02,1\u00A0km")
  end

  it "shows no distance on a collected booking card" do
    Booking.create!(post: apples, user: me, quantity: 2, collect_date: Date.current, done: true)
    sign_in me
    get bookings_path
    # Only the number: a "not_to include" with the wrong spaces would always pass
    expect(response.body).not_to include("2,1")
  end

  it "shows no distance on my own post" do
    sign_in donor
    get post_path(apples)
    expect(response.body).not_to include("de votre structure")
  end
end
