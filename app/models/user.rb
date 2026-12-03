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

  validates :name, :address, :phone, presence: true
end
