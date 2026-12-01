require "rails_helper"

RSpec.describe Post, type: :model do
  let(:user) { User.create!(email: "test@example.com", password: "password", name: "Le Panier Partagé", address: "12 rue de la République, Lyon", phone: "0400000001") }
  let(:post) do
    Post.new(name: "Pommes", category: "🍇 Fruits et légumes", quantity: 12,
             unit: "kg", limit_date: Date.current, user: user)
  end

  it "is valid with all its required attributes" do
    expect(post).to be_valid
  end

  it "belongs to a user" do
    expect(post.tap(&:save!).user).to eq(user)
  end

  it "is listed in the posts of its user" do
    post.save!
    expect(user.posts).to include(post)
  end

  # Each line is: attribute, wrong value
  [
    [:name, ""], [:category, "Jouets"], [:unit, "litres"],
    [:quantity, nil], [:quantity, 0], [:quantity, 1.5], [:quantity, 1_000_000],
    [:limit_date, nil], [:limit_date, Date.yesterday], [:user, nil]
  ].each do |attribute, value|
    it "is invalid when #{attribute} is #{value.inspect}" do
      post[attribute == :user ? :user_id : attribute] = value
      post.valid?
      expect(post.errors[attribute]).not_to be_empty
    end
  end

  it "stays valid on update after its limit_date" do
    post.save!
    post.limit_date = Date.yesterday
    expect(post).to be_valid
  end

  context "with a booking" do
    before do
      post.save!
      post.bookings.create!(user: user, quantity: 5, collect_date: Date.current)
    end

    it "is invalid when quantity is below the booked quantity" do
      post.quantity = 4
      post.valid?
      expect(post.errors[:quantity]).to include("La quantité déjà réservée est de 5 kg.")
    end

    it "is valid when quantity equals the booked quantity" do
      post.quantity = 5
      expect(post).to be_valid
    end

    it "can't be deleted" do
      expect(post.destroy).to be(false)
      expect(Post.exists?(post.id)).to be(true)
    end
  end

  describe "#available_quantity" do
    before { post.save! }

    it "is the total quantity without any booking" do
      expect(post.available_quantity).to eq(12)
    end

    it "removes the quantity of every booking" do
      post.bookings.create!(user: user, quantity: 5, collect_date: Date.current)
      post.bookings.create!(user: user, quantity: 3, collect_date: Date.current, done: true)
      expect(post.available_quantity).to eq(4)
    end

    it "is zero when everything is booked" do
      post.bookings.create!(user: user, quantity: 12, collect_date: Date.current)
      expect(post.available_quantity).to eq(0)
    end
  end
end
