module PostsHelper
  # 12 => "12 kg disponibles", 1 => "1 unité disponible"
  def available_label(post)
    quantity = post.available_quantity
    return "#{quantity} #{post.unit} disponibles" if quantity > 1

    "#{quantity} #{post.unit.delete_suffix('s')} disponible"
  end

  # "Les Jardins Solidaires" => "LJ"
  def initials(name)
    name.split.first(2).map(&:first).join.upcase
  end
end
