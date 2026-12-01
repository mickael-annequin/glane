require "rails_helper"

RSpec.describe "Bookings", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(email: "test@example.com", password: "password", name: "Le Panier Partagé", address: "12 rue de la République, Lyon", phone: "0400000001") }
  let(:giver) { User.create!(email: "giver@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot, Lyon", phone: "0400000002") }
  let(:apples) { Post.create!(name: "Pommes", category: "Fruits et légumes", quantity: 12, unit: "kg", limit_date: Date.current, user: giver) }
  let(:bread) { Post.create!(name: "Pain", category: "Boulangerie", quantity: 5, unit: "kg", limit_date: Date.current, user: giver) }

  describe "GET /bookings" do
    it "redirects to the login page when signed out" do
      get bookings_path
      expect(response).to redirect_to(new_user_session_path)
    end

    context "when signed in" do
      before { sign_in user }

      it "displays the page" do
        get bookings_path
        expect(response.body).to include("Mes réservations")
      end

      it "lists my bookings" do
        Booking.create!(quantity: 3, collect_date: Date.current, user: user, post: apples)
        get bookings_path
        expect(response.body).to include("Pommes")
      end

      it "shows the giver, the quantity and the collect date on the card" do
        Booking.create!(quantity: 3, collect_date: Date.new(2026, 12, 8), user: user, post: apples)
        get bookings_path
        expect(response.body).to include("L&#39;Escale · Lyon", "Pommes · 3 kg", "Retrait le mar. 8 déc.")
      end

      it "does not list the bookings of other users" do
        Booking.create!(quantity: 2, collect_date: Date.current, user: giver, post: bread)
        get bookings_path
        expect(response.body).not_to include("Pain")
      end

      it "shows a message when I have no booking" do
        get bookings_path
        expect(response.body).to include("Pas encore de réservation")
      end
    end
  end
end
