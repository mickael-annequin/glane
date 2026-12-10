require "rails_helper"

RSpec.describe RouteMap do
  # Geocoder test stub: every address gets the same coordinates (48.8566, 2.3522)
  let(:me) { User.create!(email: "me@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot", phone: "0400000002") }
  let(:donor) { User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005") }
  let(:route_map) { RouteMap.new(from: me, to: donor) }

  # A fake answer of the Directions API, with a route encoded as a polyline
  def directions_answer(body = { routes: [{ geometry: "abc@def" }] }.to_json)
    response = Net::HTTPOK.new("1.1", "200", "OK")
    allow(response).to receive(:body).and_return(body)
    response
  end

  before do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("MAPBOX_API_KEY").and_return("pk.server")
    allow(ENV).to receive(:[]).with("MAPBOX_PUBLIC_TOKEN").and_return("pk.public")
  end

  it "returns the image URL with the route and the two pins in the palette colours" do
    allow(Net::HTTP).to receive(:start).and_return(directions_answer)
    url = route_map.image_url
    expect(url).to start_with("https://api.mapbox.com/styles/v1/mapbox/streets-v12/static/")
    expect(url).to include("path-5+692475-0.8(abc%40def)", "pin-s+82AB7D(2.3522,48.8566)", "pin-s+692475(2.3522,48.8566)")
  end

  it "puts the public token in the image URL, never the server one" do
    allow(Net::HTTP).to receive(:start).and_return(directions_answer)
    expect(route_map.image_url).to end_with("access_token=pk.public")
  end

  it "uses the geocoder key in the image URL when there is no public token" do
    allow(ENV).to receive(:[]).with("MAPBOX_PUBLIC_TOKEN").and_return(nil)
    allow(Net::HTTP).to receive(:start).and_return(directions_answer)
    expect(route_map.image_url).to end_with("access_token=pk.server")
  end

  it "returns nil when a structure has no coordinates" do
    donor.update_columns(latitude: nil, longitude: nil)
    expect(route_map.image_url).to be_nil
  end

  it "returns nil when there is no Mapbox key" do
    allow(ENV).to receive(:[]).with("MAPBOX_API_KEY").and_return(nil)
    expect(route_map.image_url).to be_nil
  end

  it "returns nil when Mapbox does not answer" do
    allow(Net::HTTP).to receive(:start).and_raise(Net::OpenTimeout)
    expect(route_map.image_url).to be_nil
  end

  it "returns nil when Mapbox finds no route" do
    allow(Net::HTTP).to receive(:start).and_return(directions_answer({ routes: [] }.to_json))
    expect(route_map.image_url).to be_nil
  end

  it "calls the Directions API only once thanks to the cache" do
    allow(Rails).to receive(:cache).and_return(ActiveSupport::Cache::MemoryStore.new) # tests use a null cache
    allow(Net::HTTP).to receive(:start).and_return(directions_answer)
    2.times { RouteMap.new(from: me, to: donor).image_url }
    expect(Net::HTTP).to have_received(:start).once
  end
end
