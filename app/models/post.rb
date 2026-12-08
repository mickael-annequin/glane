class Post < ApplicationRecord
  CATEGORIES = ["🍇 Fruits et légumes", "🧀 Produits laitiers", "🥩 Viandes et poissons",
                "🥣 Épicerie", "🥖 Boulangerie", "🍕 Plats préparés"]
  UNITS = ["unités", "kg"]

  belongs_to :user
  # A post with bookings can't be deleted: the bookings belong to other users
  has_many :bookings, dependent: :restrict_with_error
  # Optional photo, stored on Cloudinary
  has_one_attached :photo

  validates :name, presence: { message: "Indiquez le nom du produit." }
  validates :category, inclusion: { in: CATEGORIES, message: "Choisissez une catégorie." }
  validates :unit, inclusion: { in: UNITS, message: "Choisissez une unité." }
  # The maximum avoids a database error: an integer column can't store huge numbers
  validates :quantity, numericality: { only_integer: true, greater_than: 0, less_than: 1_000_000,
                                       message: "Indiquez un nombre entier entre 1 et 999 999." }
  validates :limit_date, presence: { message: "Indiquez une date limite." }
  # Only on create: an old post must stay editable once its date has passed
  validates :limit_date, comparison: { greater_than_or_equal_to: ->(_post) { Date.current },
                                       message: "La date doit être aujourd'hui ou plus tard." },
                         allow_blank: true, on: :create

  validate :quantity_covers_bookings, on: :update

  # What is left once all the bookings are removed from the total quantity
  def available_quantity
    quantity - bookings.sum(:quantity)
  end

  def finished?
    available_quantity.zero? && bookings.all? { |booking| booking.done }
  end

  def urgent?
    return true if limit_date < Date.current + 4

    return false
  end

  def collected_quantity
    bookings.select { |booking| booking.done }.sum { |booking| booking.quantity }
  end

  private

  def quantity_covers_bookings
    return if quantity.nil? || !available_quantity.negative?

    errors.add(:quantity, "La quantité déjà réservée est de #{bookings.sum(:quantity)} #{unit}.")
  end
end
