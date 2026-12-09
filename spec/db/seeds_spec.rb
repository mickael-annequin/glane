require "rails_helper"

# Loads db/seeds.rb in the test database (rolled back after each test, no Cloudinary:
# in tests, Active Storage keeps the files on the disk). The bookings depend on the
# day the seed runs (opening_day), so we try every day of the week.
RSpec.describe "db/seeds.rb" do
  include ActiveSupport::Testing::TimeHelpers

  def run_seeds
    allow($stdout).to receive(:puts) # keeps the test output clean
    load Rails.root.join("db/seeds.rb")
  end

  # 2026-12-07 is a Monday: Monday to Sunday
  (0..6).each do |day|
    date = Date.new(2026, 12, 7) + day

    it "creates the demo data without error on a #{date.strftime('%A')}" do
      travel_to(date.to_time.change(hour: 10)) { run_seeds }

      expect([User.count, Post.count, Booking.count, Conversation.count, Message.count]).to eq([5, 18, 9, 6, 24])
    end
  end

  it "gives a logo to every structure" do
    run_seeds
    expect(User.all).to all(satisfy { |user| user.logo.attached? })
  end

  it "gives a photo to every post" do
    run_seeds
    expect(Post.all).to all(satisfy { |post| post.photo.attached? })
  end

  it "never dates a message from today" do
    run_seeds
    expect(Message.where(created_at: Date.current.all_day)).to be_empty
  end

  it "leaves an unread message for Le Panier Partagé" do
    run_seeds
    expect(User.find_by(email: "panier@example.com").unread_messages?).to be(true)
  end
end
