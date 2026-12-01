module BookingsHelper
  # "45 avenue Berthelot, 69007 Lyon" => "Lyon"
  # Without a comma we can't find the city, so we show the whole address
  def city(address)
    return address unless address.include?(",")

    address.split(",").last.gsub(/\d/, "").strip
  end

  # Upcoming: "Retrait le mar. 3 déc." / Past: "Retiré le mar. 3 déc."
  def collect_label(booking)
    date = l(booking.collect_date, format: :with_day, locale: :fr)
    booking.done ? "Retiré le #{date}" : "Retrait le #{date}"
  end

  # Opens Google Maps on the address (no API key needed)
  def directions_url(address)
    "https://www.google.com/maps/search/?api=1&query=#{CGI.escape(address)}"
  end
end
