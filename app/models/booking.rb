class Booking < ApplicationRecord
  belongs_to :user
  belongs_to :post

  validates :quantity, numericality: { only_integer: true, greater_than: 0,
                                       message: "Indiquez un nombre entier supérieur à 0." }
  validates :collect_date, presence: { message: "Indiquez une date de retrait." }
  # A finished booking can have a collect_date in the past
  validates :collect_date, comparison: { greater_than_or_equal_to: ->(_booking) { Date.current },
                                         message: "La date doit être aujourd'hui ou plus tard." },
                           allow_blank: true, on: :create, unless: :done
  validate :quantity_is_available
  validate :collect_date_before_limit_date
  validate :collect_date_on_opening_day

  private

  def quantity_is_available
    return if post.nil? || quantity.nil?

    # When we edit a booking, its own saved quantity is available again
    maximum = post.available_quantity + quantity_in_database.to_i
    errors.add(:quantity, "Il ne reste que #{maximum} #{post.unit}.") if quantity > maximum
  end

  def collect_date_before_limit_date
    return if post.nil? || collect_date.nil?

    errors.add(:collect_date, "La date dépasse la date limite de l'annonce.") if collect_date > post.limit_date
  end

  def collect_date_on_opening_day
    return if post.nil? || collect_date.nil? || post.user.opening_days.empty?

    return if post.user.opening_days.include?(collect_date.wday)

    errors.add(:collect_date,
               "La date est en dehors des jours d'ouverture.")
  end
end
