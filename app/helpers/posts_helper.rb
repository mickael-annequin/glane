module PostsHelper
  # 12 => "12 kg disponibles", 1 => "1 unité disponible"
  def available_label(post)
    quantity = post.available_quantity
    return "#{quantity} #{post.unit} disponibles" if quantity > 1

    "#{quantity} #{post.unit.delete_suffix('s')} disponible"
  end

  # For "Mes dons": 50 left out of 80 => "50 / 80 unités disponibles", 1 => "1 / 80 unité disponible"
  def stock_label(post)
    quantity = post.available_quantity
    return "#{quantity} / #{post.quantity} #{post.unit} disponibles" if quantity > 1

    "#{quantity} / #{post.quantity} #{post.unit.delete_suffix('s')} disponible"
  end

  # Distance from my structure to the donor: "à 3,2 km", "à 800 m"
  # nil for my own post, or when an address could not be located
  def distance_label(post)
    donor = post.user
    return if donor == current_user
    return unless current_user&.geocoded? && donor.geocoded?

    km = current_user.distance_to(donor)
    return "à moins de 100 m" if km < 0.1
    return "à #{(km * 1000).round(-2).to_i} m" if km < 1

    "à #{km.round(1).to_s.tr('.', ',')} km"
  end
end
