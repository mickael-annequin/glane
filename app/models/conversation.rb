class Conversation < ApplicationRecord
  belongs_to :user_a, class_name: "User"
  belongs_to :user_b, class_name: "User"
  has_many :messages, dependent: :destroy
  validate :message_sent_to_other_user

  def other_user(user)
    return user_b if user == user_a

    return user_a
  end

  # true when the other structure wrote a message that I haven't read yet
  def unread_for?(user)
    messages.unread.where.not(user: user).exists?
  end

  def self.involving(user)
    where(user_a: user).or(where(user_b: user))
  end

  private

  def message_sent_to_other_user
    return if user_a != user_b

    errors.add(:user_b, "Vous ne pouvez pas vous envoyer un message à vous-même")
  end
end
