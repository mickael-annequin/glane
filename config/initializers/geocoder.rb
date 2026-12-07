Geocoder.configure(
  # Geocoding service: Mapbox, with the key stored in .env
  lookup: :mapbox,
  api_key: ENV["MAPBOX_API_KEY"],
  # Distances in kilometres
  units: :km
)
