class User < ApplicationRecord
  OPENING_DAYS = [["Lundi", 1],
                  ["Mardi", 2],
                  ["Mercredi", 3],
                  ["Jeudi", 4],
                  ["Vendredi", 5],
                  ["Samedi", 6],
                  ["Dimanche", 0]]
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :posts
  has_many :bookings

  # Optional logo, shown instead of the initials (stored on Cloudinary with Active Storage)
  has_one_attached :logo

  has_many :messages, dependent: :destroy
  has_many :conversations_as_a, class_name: "Conversation", foreign_key: :user_a_id, dependent: :destroy
  has_many :conversations_as_b, class_name: "Conversation", foreign_key: :user_b_id, dependent: :destroy

  validates :name, :address, :phone, presence: true

  # Turns the address into latitude/longitude with Mapbox, only when the address changes
  geocoded_by :address
  after_validation :geocode, if: :will_save_change_to_address?

  # For the navbar avatar: "Le Brin de blé" => "LB" (falls back to the email: "contact@..." => "C")
  # The variable must not be called "name": it would hide the name attribute
  def initials
    source = name.presence || email.split("@").first
    source.split(/[\s._-]+/).first(2).map(&:first).join.upcase
  end

  def unread_messages?
    Message.unread
           .where(conversation: Conversation.involving(self))
           .where.not(user: self)
           .exists?
  end

  def opening_day_names
    open_days = OPENING_DAYS.select do |_name, number|
      opening_days.include?(number)
    end

    open_days.map do |name, _number|
      name
    end
  end
end
