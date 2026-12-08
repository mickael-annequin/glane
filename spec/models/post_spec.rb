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

  it "is valid without a photo" do
    expect(post.photo).not_to be_attached
    expect(post).to be_valid
  end

  it "can have a photo attached" do
    post.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
    expect(post.tap(&:save!).photo).to be_attached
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

  describe "#finished?" do
    before { post.save! }

    it "is not finished without any booking" do
      expect(post.finished?).to be(false)
    end

    it "is not finished while a booking is waiting to be collected" do
      post.bookings.create!(user: user, quantity: 12, collect_date: Date.current)
      expect(post.finished?).to be(false)
    end

    it "is not finished when only a part was booked and collected" do
      post.bookings.create!(user: user, quantity: 6, collect_date: Date.current, done: true)
      expect(post.finished?).to be(false)
    end

    it "is finished when everything is booked and collected" do
      post.bookings.create!(user: user, quantity: 12, collect_date: Date.current, done: true)
      expect(post.finished?).to be(true)
    end
  end

  describe "#collected_quantity" do
    before { post.save! }

    it "is 0 without any collected booking" do
      post.bookings.create!(user: user, quantity: 2, collect_date: Date.current)
      expect(post.collected_quantity).to eq(0)
    end

    it "counts only the collected bookings" do
      post.bookings.create!(user: user, quantity: 6, collect_date: Date.current, done: true)
      post.bookings.create!(user: user, quantity: 2, collect_date: Date.current)
      expect(post.collected_quantity).to eq(6)
    end
  end
end
