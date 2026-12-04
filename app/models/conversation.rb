class Conversation < ApplicationRecord
  belongs_to :user_a, class_name: "User"
  belongs_to :user_b, class_name: "User"
  has_many :messages, dependent: :destroy

  def other_user(user)
    return user_b if user == user_a

    return user_a
  end
end
