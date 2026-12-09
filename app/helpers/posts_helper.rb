module PostsHelper
  # Non-breaking space: looks like a normal space, but the line never breaks here,
  # so a number always stays with its unit ("1,1 km", "35 unités").
  # Written " " so it can be seen in the code (a pasted one looks exactly like a normal space).
  NBSP = " "

  # 12 => "12 kg disponibles", 1 => "1 unité disponible"
  def available_label(post)
    quantity = post.available_quantity
    return "#{quantity}#{NBSP}#{post.unit} disponibles" if quantity > 1

    "#{quantity}#{NBSP}#{post.unit.delete_suffix('s')} disponible"
  end

  # For "Mes dons": 50 left out of 80 => "50 / 80 unités disponibles", 1 => "1 / 80 unité disponible"
  def stock_label(post)
    quantity = post.available_quantity
    return "#{quantity} / #{post.quantity}#{NBSP}#{post.unit} disponibles" if quantity > 1

    "#{quantity} / #{post.quantity}#{NBSP}#{post.unit.delete_suffix('s')} disponible"
  end

  # Distance from my structure to the donor: "à 3,2 km", "à 800 m"
  # nil for my own post, or when an address could not be located
  def distance_label(post)
    donor = post.user
    return if donor == current_user
    return unless current_user&.geocoded? && donor.geocoded?

    km = current_user.distance_to(donor)
    return "à#{NBSP}moins de 100#{NBSP}m" if km < 0.1
    return "à#{NBSP}#{(km * 1000).round(-2).to_i}#{NBSP}m" if km < 1

    "à#{NBSP}#{km.round(1).to_s.tr('.', ',')}#{NBSP}km"
  end
end
