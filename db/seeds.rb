# WARNING: this file deletes all existing data before creating the demo data.

puts "Cleaning database..."
# Order matters: messages depend on conversations, bookings depend on posts,
# and conversations and posts depend on users
Message.destroy_all
Conversation.destroy_all
Booking.destroy_all
Post.destroy_all
User.destroy_all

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

shelter = User.create!(
  email: "escale@example.com",
  password: password,
  name: "Centre d'hébergement L'Escale",
  address: "45 avenue Berthelot, 69007 Lyon",
  phone: "04 00 00 00 02",
  opening: "8h-20h",
  opening_days: [1, 2, 3, 4, 5, 6, 0]
)

grocery = User.create!(
  email: "epicerie@example.com",
  password: password,
  name: "L'Épicerie du Coin Solidaire",
  address: "8 rue Paul Bert, 69003 Lyon",
  phone: "04 00 00 00 03",
  opening: "10h-18h",
  opening_days: [2, 3, 4, 5, 6]
)

restaurant = User.create!(
  email: "table@example.com",
  password: password,
  name: "La Table d'Insertion",
  address: "27 grande rue de la Croix-Rousse, 69004 Lyon",
  phone: "04 00 00 00 04",
  opening: "8h-16h",
  opening_days: [1, 2, 3, 4, 5]
)

farm = User.create!(
  email: "jardins@example.com",
  password: password,
  name: "Les Jardins Solidaires",
  address: "3 chemin du Moulin, 69120 Vaulx-en-Velin",
  phone: "04 00 00 00 05",
  opening: "8h-13h",
  opening_days: [1, 2, 3, 4, 5, 6]
)

puts "Creating posts..."
carrots = Post.create!(
  name: "Carottes", detail: "Carottes de saison, non lavées",
  category: "🍇 Fruits et légumes", quantity: 40, unit: "kg",
  limit_date: Date.today + 10, other: "Prévoir des cagettes", user: farm
)

Post.create!(
  name: "Pommes", detail: "Pommes de petit calibre, variété Gala",
  category: "🍇 Fruits et légumes", quantity: 25, unit: "kg",
  limit_date: Date.today + 14, other: "Prévoir des cagettes", user: farm
)

Post.create!(
  name: "Courges", detail: "Butternuts et potimarrons",
  category: "🍇 Fruits et légumes", quantity: 30, unit: "unités",
  limit_date: Date.today + 30, other: "Accès en voiture possible", user: farm
)

yogurts = Post.create!(
  name: "Yaourts nature", detail: "Yaourts de 125 g",
  category: "🧀 Produits laitiers", quantity: 120, unit: "unités",
  limit_date: Date.today + 5, other: "Prévoir une glacière", user: food_bank
)

Post.create!(
  name: "Emmental râpé", detail: "Sachets de 200 g",
  category: "🧀 Produits laitiers", quantity: 35, unit: "unités",
  limit_date: Date.today + 12, other: "Prévoir une glacière", user: grocery
)

Post.create!(
  name: "Cuisses de poulet", detail: "Surgelées, en sachets de 1 kg",
  category: "🥩 Viandes et poissons", quantity: 15, unit: "kg",
  limit_date: Date.today + 60, other: "Transport surgelé obligatoire", user: food_bank
)

pasta = Post.create!(
  name: "Pâtes", detail: "Paquets de 500 g",
  category: "🥣 Épicerie", quantity: 80, unit: "unités",
  limit_date: Date.today + 180, other: "Se présenter à l'accueil", user: grocery
)

rice = Post.create!(
  name: "Riz long", detail: "Sacs de 5 kg",
  category: "🥣 Épicerie", quantity: 50, unit: "kg",
  limit_date: Date.today + 200, other: "Se présenter à l'accueil", user: shelter
)

bread = Post.create!(
  name: "Pains de campagne", detail: "Pains de la veille",
  category: "🥖 Boulangerie", quantity: 20, unit: "unités",
  limit_date: Date.today + 3, other: "Prévoir des sacs", user: restaurant
)

Post.create!(
  name: "Lasagnes aux légumes", detail: "Barquettes individuelles",
  category: "🍕 Plats préparés", quantity: 18, unit: "unités",
  limit_date: Date.today + 2, other: "Contient du gluten et du lait", user: restaurant
)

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

# This booking takes all the available quantity
Booking.create!(
  quantity: 20, collect_date: opening_day(restaurant, Date.today + 1),
  message: "Nous prenons tout le lot, merci !", user: shelter, post: bread
)

puts "Creating conversations..."
# Messages alternate between the two structures, in the order they are created
pasta_chat = Conversation.create!(user_a: food_bank, user_b: grocery)
pasta_chat.messages.create!(user: food_bank, content: "Bonjour ! Nous avons réservé 30 paquets de pâtes. Est-ce que 11h vous convient pour le retrait ?")
pasta_chat.messages.create!(user: grocery, content: "Bonjour, oui 11h c'est parfait. Présentez-vous à l'accueil, on vous aura préparé les cartons.")
pasta_chat.messages.create!(user: food_bank, content: "Super, merci beaucoup ! À bientôt.")

yogurts_chat = Conversation.create!(user_a: shelter, user_b: food_bank)
yogurts_chat.messages.create!(user: shelter, content: "Bonjour, pour les yaourts : une grande glacière suffira pour 40 unités ?")
yogurts_chat.messages.create!(user: food_bank, content: "Oui, sans problème. Il nous en reste encore 80 si vous en voulez davantage.")
yogurts_chat.messages.create!(user: shelter, content: "Merci, on en reste à 40 pour cette fois, nos frigos sont déjà bien remplis.")
yogurts_chat.messages.create!(user: food_bank, content: "Très bien, à bientôt alors !")

carrots_chat = Conversation.create!(user_a: restaurant, user_b: farm)
carrots_chat.messages.create!(user: restaurant, content: "Bonjour ! Vos carottes tombent à pic pour nos ateliers de cuisine. On peut passer en début de matinée ?")
carrots_chat.messages.create!(user: farm, content: "Bonjour, oui, nous sommes là dès 8h. Pensez à apporter des cagettes.")
carrots_chat.messages.create!(user: restaurant, content: "C'est noté, merci ! On vous fera goûter le velouté.")

puts "Done! #{User.count} users, #{Post.count} posts, #{Booking.count} bookings, " \
     "#{Conversation.count} conversations, #{Message.count} messages."
