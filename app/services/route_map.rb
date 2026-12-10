# A small map image with the driving route between two structures (Mapbox Static Images API).
# Example: RouteMap.new(from: current_user, to: donor).image_url
# Returns nil (nothing to show) when a structure has no coordinates, a token is missing
# or Mapbox does not answer: the page never shows a broken image.
class RouteMap
  DIRECTIONS_URL = "https://api.mapbox.com/directions/v5/mapbox/driving/"
  # streets-v12: the town names stay readable (light-v11, all grey, was hard to read)
  STATIC_URL = "https://api.mapbox.com/styles/v1/mapbox/streets-v12/static/"
  # "Iris garden" colours (see app/assets/stylesheets/config/_colors.scss), without the "#"
  VIOLET = "692475"
  SAGE = "82AB7D"

  def initialize(from:, to:)
    @from = from
    @to = to
  end

  def image_url
    return unless @from.geocoded? && @to.geocoded?
    return if server_token.blank? || image_token.blank?

    polyline = route_polyline
    return if polyline.nil?

    overlays = [
      "path-5+#{VIOLET}-0.8(#{ERB::Util.url_encode(polyline)})", # the route
      "pin-s+#{SAGE}(#{lon_lat(@from)})",                        # my structure
      "pin-s+#{VIOLET}(#{lon_lat(@to)})"                         # the donor
    ].join(",")
    "#{STATIC_URL}#{overlays}/auto/600x300@2x?padding=40&access_token=#{image_token}"
  end

  private

  # The route, kept 1 day in the cache: reloading the page does not call Mapbox again.
  # The key uses the coordinates, so a new address gives a new route.
  # skip_nil: a failed call is not kept, the next visit tries again.
  def route_polyline
    cache_key = ["route", lon_lat(@from), lon_lat(@to)]
    Rails.cache.fetch(cache_key, expires_in: 1.day, skip_nil: true) { fetch_polyline }
  end

  # Asks the Directions API for the route, encoded as a "polyline" (a short text)
  def fetch_polyline
    uri = URI("#{DIRECTIONS_URL}#{lon_lat(@from)};#{lon_lat(@to)}")
    uri.query = URI.encode_www_form(geometries: "polyline", overview: "simplified", access_token: server_token)

    # Written in the log of "rails s": reloading the page must not show this line again (cache)
    Rails.logger.info("RouteMap: calling the Mapbox Directions API")

    # Short timeouts: if Mapbox is slow, the page shows without the map
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 2, read_timeout: 2) do |http|
      http.get(uri.request_uri)
    end
    return unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body).dig("routes", 0, "geometry")
  rescue StandardError => e # no network, timeout, unexpected answer...
    Rails.logger.warn("RouteMap: #{e.class} #{e.message}")
    nil
  end

  # Mapbox wants "longitude,latitude" (in this order)
  def lon_lat(user)
    "#{user.longitude},#{user.latitude}"
  end

  # Server side only (never in the HTML): the key already used by geocoder
  def server_token
    ENV["MAPBOX_API_KEY"]
  end

  # Visible in the HTML: a public token (pk.), ideally restricted to our URLs in Mapbox
  def image_token
    ENV["MAPBOX_PUBLIC_TOKEN"].presence || ENV["MAPBOX_API_KEY"]
  end
end
