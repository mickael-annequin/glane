require "rails_helper"

RSpec.describe "Bookings", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:donor) { User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005") }
  let(:user) { User.create!(email: "test@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot", phone: "0400000002") }
  let!(:apples) do
    Post.create!(name: "Pommes", category: "Fruits et légumes", quantity: 12, unit: "kg",
                 limit_date: Date.current + 5, user: donor)
  end
  let(:valid_params) { { quantity: 5, collect_date: Date.current + 1, message: "Vers 11h" } }

  def create_booking(params = {})
    post post_bookings_path(apples), params: { booking: valid_params.merge(params) }
  end

  context "when signed out" do
    it "redirects the form to the login page" do
      get new_post_booking_path(apples)
      expect(response).to redirect_to(new_user_session_path)
    end

    it "does not create a booking" do
      expect { create_booking }.not_to change(Booking, :count)
    end
  end

  context "when signed in" do
    before { sign_in user }

    it "displays the form" do
      get new_post_booking_path(apples)
      expect(response.body).to include("Réserver ce surplus", "sur 12 kg disponibles")
    end

    it "creates a booking for the current user" do
      expect { create_booking }.to change(user.bookings, :count).by(1)
    end

    it "saves the booking on the right post" do
      create_booking
      expect(Booking.last).to have_attributes(post: apples, quantity: 5, message: "Vers 11h", done: false)
    end

    it "redirects to the post with a success message" do
      create_booking
      expect(response).to redirect_to(post_path(apples))
      follow_redirect!
      expect(response.body).to include("Votre réservation a bien été enregistrée.", "7 kg disponibles")
    end

    it "ignores the user_id and done params" do
      create_booking(user_id: donor.id, done: true)
      expect(Booking.last).to have_attributes(user: user, done: false)
    end

    it "does not create an invalid booking" do
      expect { create_booking(quantity: 13) }.not_to change(Booking, :count)
    end

    it "displays the form again with the error" do
      create_booking(quantity: 13)
      expect(response).to have_http_status(422)
      expect(response.body).to include("Il ne reste que 12 kg.")
    end

    it "refuses an expired post" do
      apples.update!(limit_date: Date.yesterday)
      expect { create_booking }.not_to change(Booking, :count)
      expect(response).to redirect_to(post_path(apples))
    end

    it "refuses a fully booked post" do
      create_booking(quantity: 12)
      get new_post_booking_path(apples)
      expect(response).to redirect_to(post_path(apples))
    end
  end

  context "when signed in as the donor" do
    before { sign_in donor }

    it "redirects the form to the post" do
      get new_post_booking_path(apples)
      expect(response).to redirect_to(post_path(apples))
    end

    it "does not create a booking" do
      expect { create_booking }.not_to change(Booking, :count)
    end
  end

  describe "GET /bookings" do
    it "redirects to the login page when signed out" do
      get bookings_path
      expect(response).to redirect_to(new_user_session_path)
    end

    context "when signed in" do
      before { sign_in user }

      it "displays the page" do
        get bookings_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Mes réservations")
      end

      it "lists my bookings" do
        Booking.create!(quantity: 3, collect_date: Date.current + 1, user: user, post: apples)
        get bookings_path
        expect(response.body).to include("Pommes · 3 kg")
      end

      it "shows the donor and the collect date on the card" do
        Booking.create!(quantity: 3, collect_date: Date.current + 1, user: user, post: apples)
        get bookings_path
        date = I18n.l(Date.current + 1, format: :with_day, locale: :fr)
        expect(response.body).to include("Les Jardins", "Retrait le #{date}")
      end

      it "does not list the bookings of other users" do
        Booking.create!(quantity: 2, collect_date: Date.current + 1, user: donor, post: apples)
        get bookings_path
        expect(response.body).not_to include("Pommes · 2 kg")
      end

      it "shows a message when I have no booking" do
        get bookings_path
        expect(response.body).to include("Pas encore de réservation")
      end
    end
  end

  describe "GET /bookings/:id" do
    let(:booking) { Booking.create!(quantity: 3, collect_date: Date.current + 1, message: "Vers 11h", user: user, post: apples) }

    it "redirects to the login page when signed out" do
      get booking_path(booking)
      expect(response).to redirect_to(new_user_session_path)
    end

    context "when signed in" do
      before { sign_in user }

      it "displays my booking" do
        get booking_path(booking)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Ma réservation", "Pommes", "3 kg réservés")
      end

      it "shows the donor contact to collect the food" do
        get booking_path(booking)
        expect(response.body).to include("3 chemin du Moulin", "tel:0400000005")
      end

      it "shows my message" do
        get booking_path(booking)
        expect(response.body).to include("Vers 11h")
      end

      it "does not show the booking of another user" do
        other_booking = Booking.create!(quantity: 2, collect_date: Date.current + 1, user: donor, post: apples)
        get booking_path(other_booking)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
