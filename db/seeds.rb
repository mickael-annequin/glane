# WARNING: this file deletes all existing data before creating the demo data.

puts "Cleaning database..."
# Order matters: messages depend on conversations, bookings depend on posts,
# and conversations and posts depend on users
Message.destroy_all
Conversation.destroy_all
Booking.destroy_all
Post.destroy_all
User.destroy_all

# Attaches an image from db/seeds/images/ to a logo or a photo.
# The images are only read here: db:seed uploads them to Cloudinary, and the site shows them from there.
# If the file is missing, the seed skips it instead of crashing.
# Example: attach_image(food_bank.logo, "logos/panier.png")
def attach_image(attachment, path)
  file_path = Rails.root.join("db/seeds/images", path)
  unless File.exist?(file_path)
    puts "  (image missing, skipped: db/seeds/images/#{path})"
    return
  end

  content_type = path.end_with?(".png") ? "image/png" : "image/jpeg"
  attachment.attach(io: File.open(file_path), filename: File.basename(path), content_type: content_type)
end

puts "Creating users..."
password = "password"

# opening_days uses Date#wday numbers: 0 = Sunday, 1 = Monday ... 6 = Saturday

food_bank = User.create!(
  email: "panier@example.com",
  password: password,
  name: "Le Panier Partagé",
  address: "12 rue de la République, 69002 Lyon",
  phone: "04 00 00 00 01",
  opening: "9h-17h",
  opening_days: [1, 2, 3, 4, 5]
)
attach_image(food_bank.logo, "logos/panier.png")

shelter = User.create!(
  email: "escale@example.com",
  password: password,
  name: "Centre d'hébergement L'Escale",
  address: "45 avenue Berthelot, 69007 Lyon",
  phone: "04 00 00 00 02",
  opening: "8h-20h",
  opening_days: [1, 2, 3, 4, 5, 6, 0]
)
attach_image(shelter.logo, "logos/escale.png")

grocery = User.create!(
  email: "epicerie@example.com",
  password: password,
  name: "L'Épicerie du Coin Solidaire",
  address: "8 rue Paul Bert, 69003 Lyon",
  phone: "04 00 00 00 03",
  opening: "10h-18h",
  opening_days: [2, 3, 4, 5, 6]
)
attach_image(grocery.logo, "logos/epicerie.png")

restaurant = User.create!(
  email: "table@example.com",
  password: password,
  name: "La Table d'Insertion",
  address: "27 grande rue de la Croix-Rousse, 69004 Lyon",
  phone: "04 00 00 00 04",
  opening: "8h-16h",
  opening_days: [1, 2, 3, 4, 5]
)
attach_image(restaurant.logo, "logos/table.png")

farm = User.create!(
  email: "jardins@example.com",
  password: password,
  name: "Les Jardins Solidaires",
  address: "2 rue Émile Zola, 69120 Vaulx-en-Velin",
  phone: "04 00 00 00 05",
  opening: "8h-13h",
  opening_days: [1, 2, 3, 4, 5, 6]
)
attach_image(farm.logo, "logos/jardins.png")

puts "Creating posts..."
carrots = Post.create!(
  name: "Carottes", detail: "Carottes de saison, non lavées",
  category: "🍇 Fruits et légumes", quantity: 40, unit: "kg",
  limit_date: Date.today + 10, other: "Prévoir des cagettes", user: farm
)
attach_image(carrots.photo, "posts/carottes.jpg")

apples = Post.create!(
  name: "Pommes", detail: "Pommes de petit calibre, variété Gala",
  category: "🍇 Fruits et légumes", quantity: 25, unit: "kg",
  limit_date: Date.today + 14, other: "Prévoir des cagettes", user: farm
)
attach_image(apples.photo, "posts/pommes.jpg")

squashes = Post.create!(
  name: "Courges", detail: "Butternuts et potimarrons",
  category: "🍇 Fruits et légumes", quantity: 30, unit: "unités",
  limit_date: Date.today + 30, other: "Accès en voiture possible", user: farm
)
attach_image(squashes.photo, "posts/courges.jpg")

yogurts = Post.create!(
  name: "Yaourts nature", detail: "Yaourts de 125 g",
  category: "🧀 Produits laitiers", quantity: 120, unit: "unités",
  limit_date: Date.today + 5, other: "Prévoir une glacière", user: food_bank
)
attach_image(yogurts.photo, "posts/yaourts.jpg")

cheese = Post.create!(
  name: "Emmental râpé", detail: "Sachets de 200 g",
  category: "🧀 Produits laitiers", quantity: 35, unit: "unités",
  limit_date: Date.today + 12, other: "Prévoir une glacière", user: grocery
)
attach_image(cheese.photo, "posts/emmental.jpg")

chicken = Post.create!(
  name: "Cuisses de poulet", detail: "Surgelées, en sachets de 1 kg",
  category: "🥩 Viandes et poissons", quantity: 15, unit: "kg",
  limit_date: Date.today + 60, other: "Transport surgelé obligatoire", user: food_bank
)
attach_image(chicken.photo, "posts/poulet.jpg")

pasta = Post.create!(
  name: "Pâtes", detail: "Paquets de 500 g",
  category: "🥣 Épicerie", quantity: 80, unit: "unités",
  limit_date: Date.today + 180, other: "Se présenter à l'accueil", user: grocery
)
attach_image(pasta.photo, "posts/pates.jpg")

rice = Post.create!(
  name: "Riz long", detail: "Sacs de 5 kg",
  category: "🥣 Épicerie", quantity: 50, unit: "kg",
  limit_date: Date.today + 200, other: "Se présenter à l'accueil", user: shelter
)
attach_image(rice.photo, "posts/riz.jpg")

bread = Post.create!(
  name: "Pains de campagne", detail: "Pains de la veille",
  category: "🥖 Boulangerie", quantity: 20, unit: "unités",
  limit_date: Date.today + 3, other: "Prévoir des sacs", user: restaurant
)
attach_image(bread.photo, "posts/pains.jpg")

lasagna = Post.create!(
  name: "Lasagnes aux légumes", detail: "Barquettes individuelles",
  category: "🍕 Plats préparés", quantity: 18, unit: "unités",
  limit_date: Date.today + 2, other: "Contient du gluten et du lait", user: restaurant
)
attach_image(lasagna.photo, "posts/lasagnes.jpg")

milk = Post.create!(
  name: "Lait demi-écrémé", detail: "Briques de 1 L, UHT",
  category: "🧀 Produits laitiers", quantity: 48, unit: "unités",
  limit_date: Date.today + 20, other: "Se présenter à l'accueil", user: shelter
)
attach_image(milk.photo, "posts/lait.jpg")

minced_steaks = Post.create!(
  name: "Steaks hachés", detail: "Surgelés, barquettes de 10 steaks",
  category: "🥩 Viandes et poissons", quantity: 10, unit: "kg",
  limit_date: Date.today + 45, other: "Transport surgelé obligatoire", user: restaurant
)
attach_image(minced_steaks.photo, "posts/steaks.jpg")

cod = Post.create!(
  name: "Filets de cabillaud", detail: "Surgelés, sachets de 1 kg",
  category: "🥩 Viandes et poissons", quantity: 8, unit: "kg",
  limit_date: Date.today + 40, other: "Transport surgelé obligatoire", user: grocery
)
attach_image(cod.photo, "posts/cabillaud.jpg")

canned_vegetables = Post.create!(
  name: "Conserves de légumes", detail: "Haricots verts et petits pois, boîtes de 400 g",
  category: "🥣 Épicerie", quantity: 60, unit: "unités",
  limit_date: Date.today + 300, other: "Se présenter à l'accueil", user: shelter
)
attach_image(canned_vegetables.photo, "posts/conserves.jpg")

pastries = Post.create!(
  name: "Viennoiseries", detail: "Croissants et pains au chocolat de la veille",
  category: "🥖 Boulangerie", quantity: 30, unit: "unités",
  limit_date: Date.today + 1, other: "Prévoir des sacs", user: restaurant
)
attach_image(pastries.photo, "posts/viennoiseries.jpg")

sandwich_bread = Post.create!(
  name: "Pain de mie", detail: "Paquets de 500 g",
  category: "🥖 Boulangerie", quantity: 25, unit: "unités",
  limit_date: Date.today + 8, other: "Se présenter à l'accueil", user: shelter
)
attach_image(sandwich_bread.photo, "posts/pain-de-mie.jpg")

soups = Post.create!(
  name: "Soupes de légumes", detail: "Briques de 1 L",
  category: "🍕 Plats préparés", quantity: 40, unit: "unités",
  limit_date: Date.today + 25, other: "Se présenter à l'accueil", user: food_bank
)
attach_image(soups.photo, "posts/soupes.jpg")

tabbouleh = Post.create!(
  name: "Taboulé", detail: "Barquettes individuelles",
  category: "🍕 Plats préparés", quantity: 12, unit: "unités",
  limit_date: Date.today + 2, other: "Prévoir une glacière", user: grocery
)
attach_image(tabbouleh.photo, "posts/taboule.jpg")

puts "Creating bookings..."
# A booking must be collected on a day when the donor is open.
# This method moves the date to the next opening day (step: 1)
# or to the previous one (step: -1), so the seed works any day of the week.
def opening_day(user, date, step: 1)
  date += step until user.opening_days.include?(date.wday)
  date
end

# Finished bookings: already collected
Booking.create!(
  quantity: 10, collect_date: opening_day(farm, Date.today - 2, step: -1), done: true,
  message: "Merci, nous passerons dans la matinée.", user: shelter, post: carrots
)

Booking.create!(
  quantity: 20, collect_date: opening_day(shelter, Date.today - 1, step: -1), done: true,
  message: "Nous viendrons avec une camionnette.", user: food_bank, post: rice
)

# Upcoming bookings
Booking.create!(
  quantity: 15, collect_date: opening_day(farm, Date.today + 1),
  message: "Pour nos ateliers de cuisine.", user: restaurant, post: carrots
)

Booking.create!(
  quantity: 40, collect_date: opening_day(food_bank, Date.today + 2),
  message: "Nous apporterons une glacière.", user: shelter, post: yogurts
)

Booking.create!(
  quantity: 30, collect_date: opening_day(grocery, Date.today + 3),
  message: "Est-il possible de passer vers 11h ?", user: food_bank, post: pasta
)

# This booking takes all the available quantity: the bread disappears from the home page
Booking.create!(
  quantity: 20, collect_date: opening_day(restaurant, Date.today + 1),
  message: "Nous prenons tout le lot, merci !", user: shelter, post: bread
)

# No booking on an urgent post: opening_day could move the date past its limit date
Booking.create!(
  quantity: 12, collect_date: opening_day(shelter, Date.today + 2),
  message: "Pour les repas de nos bénévoles.", user: farm, post: canned_vegetables
)

Booking.create!(
  quantity: 24, collect_date: opening_day(shelter, Date.today + 1),
  message: "Nous passerons en fin de matinée.", user: grocery, post: milk
)

Booking.create!(
  quantity: 4, collect_date: opening_day(restaurant, Date.today + 2),
  message: "Nous apporterons une glacière.", user: food_bank, post: minced_steaks
)

puts "Creating conversations..."
# The date and time of a message, a few days ago (never today: a message at 9h
# would be in the future if the seed runs at 8h).
# Example: sent_at(3, 9, 15) => 3 days ago at 9:15
def sent_at(days_ago, hour, minute)
  days_ago.days.ago.change(hour: hour, min: minute)
end

# Creates a message at a given date. By default it has been read a few minutes later;
# with read: false, it stays unread (the receiver sees the notification badge).
def add_message(conversation, author, content, date, read: true)
  read_at = nil
  read_at = date + 12.minutes if read

  conversation.messages.create!(
    user: author, content: content,
    created_at: date, updated_at: date, read_at: read_at
  )
end

# Messages are created from the oldest to the most recent, in each conversation

# A partnership between the grocery and the farm, not linked to a post
partnership_chat = Conversation.create!(user_a: grocery, user_b: farm)
add_message(partnership_chat, grocery, "Bonjour ! Nous voyons souvent vos annonces de légumes. Seriez-vous d'accord pour qu'on vous prévienne en priorité quand on a besoin de fruits et légumes ?", sent_at(10, 10, 5))
add_message(partnership_chat, farm, "Bonjour, avec plaisir ! Nous avons des surplus presque toutes les semaines en ce moment.", sent_at(10, 11, 40))
add_message(partnership_chat, grocery, "Parfait. De notre côté, on peut vous donner des cagettes vides si ça vous rend service.", sent_at(9, 9, 20))
add_message(partnership_chat, farm, "Ça nous arrangerait beaucoup, on en manque toujours. Merci !", sent_at(9, 10, 2))

# Rice (collected), then yogurts: the same two structures, so one conversation
yogurts_chat = Conversation.create!(user_a: food_bank, user_b: shelter)
add_message(yogurts_chat, food_bank, "Bonjour, nous avons réservé 20 kg de riz. Nous viendrons avec une camionnette, y a-t-il un accès pour se garer ?", sent_at(8, 14, 10))
add_message(yogurts_chat, shelter, "Bonjour ! Oui, il y a une place de livraison devant l'entrée, vous pouvez vous y arrêter.", sent_at(8, 15, 30))
add_message(yogurts_chat, food_bank, "Riz bien récupéré, merci pour l'accueil !", sent_at(1, 16, 45))
add_message(yogurts_chat, shelter, "Avec plaisir ! D'ailleurs, nous avons réservé 40 de vos yaourts. Une grande glacière suffira ?", sent_at(1, 17, 20))
add_message(yogurts_chat, food_bank, "Oui, sans problème. Il nous en reste encore 80 si vous en voulez davantage.", sent_at(1, 17, 55))
add_message(yogurts_chat, shelter, "Merci, on en reste à 40 pour cette fois, nos frigos sont déjà bien remplis.", sent_at(1, 18, 30))

# Carrots collected by the shelter
carrots_chat = Conversation.create!(user_a: shelter, user_b: farm)
add_message(carrots_chat, shelter, "Bonjour, nous passerons chercher les 10 kg de carottes demain matin vers 9h.", sent_at(3, 18, 5))
add_message(carrots_chat, farm, "C'est noté, on vous les prépare. Pensez à prendre des cagettes !", sent_at(3, 18, 40))
add_message(carrots_chat, shelter, "Carottes récupérées, merci beaucoup ! Elles sont superbes.", sent_at(2, 9, 25))
# Canned vegetables booked by the farm, in the same conversation
add_message(carrots_chat, farm, "Bonjour ! Nous avons réservé 12 boîtes de conserves de légumes pour les repas de nos bénévoles. On peut passer après 14h ?", sent_at(1, 13, 10))
add_message(carrots_chat, shelter, "Bien sûr, nous sommes ouverts tous les jours jusqu'à 20h. À bientôt !", sent_at(1, 13, 45))

# Carrots booked by the restaurant
workshop_chat = Conversation.create!(user_a: restaurant, user_b: farm)
add_message(workshop_chat, restaurant, "Bonjour ! Vos carottes tombent à pic pour nos ateliers de cuisine. On peut passer en début de matinée ?", sent_at(2, 11, 15))
add_message(workshop_chat, farm, "Bonjour, oui, nous sommes là dès 8h. Pensez à apporter des cagettes.", sent_at(2, 12, 0))
add_message(workshop_chat, restaurant, "C'est noté, merci ! On vous fera goûter le velouté.", sent_at(2, 12, 20))

# Pasta booked by the food bank: the last message is unread for the food bank
pasta_chat = Conversation.create!(user_a: food_bank, user_b: grocery)
add_message(pasta_chat, food_bank, "Bonjour ! Nous avons réservé 30 paquets de pâtes. Est-ce que 11h vous convient pour le retrait ?", sent_at(1, 10, 30))
add_message(pasta_chat, grocery, "Bonjour, oui 11h c'est parfait. Présentez-vous à l'accueil.", sent_at(1, 11, 10))
add_message(pasta_chat, food_bank, "Super, merci beaucoup ! À bientôt.", sent_at(1, 11, 25))
add_message(pasta_chat, grocery, "Petite précision : l'entrée de l'accueil se trouve dans la cour, à gauche après le portail. On vous aura préparé les cartons.", sent_at(1, 14, 0), read: false)

# Bread booked by the shelter: the last message is unread for the shelter
bread_chat = Conversation.create!(user_a: shelter, user_b: restaurant)
add_message(bread_chat, shelter, "Bonjour, nous prenons tout le lot de pains de campagne. Ils seront parfaits pour les repas du soir.", sent_at(1, 8, 50))
add_message(bread_chat, restaurant, "Bonjour, merci ! Nous vous les mettons de côté dans des sacs. Il nous reste aussi des lasagnes aux légumes si ça vous intéresse.", sent_at(1, 9, 35), read: false)

puts "Done! #{User.count} users, #{Post.count} posts, #{Booking.count} bookings, " \
     "#{Conversation.count} conversations, #{Message.count} messages."
