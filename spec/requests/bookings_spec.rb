require "rails_helper"

RSpec.describe "Bookings", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:donor) { User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005") }
  let(:user) { User.create!(email: "test@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot", phone: "0400000002") }
  let!(:apples) do
    Post.create!(name: "Pommes", category: "🍇 Fruits et légumes", quantity: 12, unit: "kg",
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
      assert_select "h1", "Réserver"
      expect(response.body).to include("sur 12\u00A0kg disponibles")
    end

    it "creates a booking for the current user" do
      expect { create_booking }.to change(user.bookings, :count).by(1)
    end

    it "saves the booking on the right post" do
      create_booking
      expect(Booking.last).to have_attributes(post: apples, quantity: 5, message: "Vers 11h", done: false)
    end

    it "redirects to the confirmation page with a success message" do
      create_booking
      expect(response).to redirect_to(booking_confirmation_path(Booking.last))
      follow_redirect!
      expect(response.body).to include("Votre réservation a bien été enregistrée.", "C'est réservé !", "5 kg réservés")
    end

    it "shows a Message button to the donor on the confirmation page" do
      create_booking
      follow_redirect!
      assert_select "form[action='#{conversations_path}'] input[name='conversation[user_b_id]'][value='#{donor.id}']"
      assert_select "form[action='#{conversations_path}'] button.confirmation-secondary", text: /Message/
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

      it "shows the basket icon on the card when the post has no photo" do
        Booking.create!(quantity: 3, collect_date: Date.current + 1, user: user, post: apples)
        get bookings_path
        assert_select ".booking-card .booking-card-icon .fa-basket-shopping"
      end

      context "when the post has a photo" do
        # No CLOUDINARY_URL in tests: cl_image_tag needs a cloud name to build the image URL
        before { Cloudinary.config.cloud_name = "glane-test" }
        after { Cloudinary.config.cloud_name = nil }

        it "shows the photo on the card instead of the basket icon" do
          apples.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          Booking.create!(quantity: 3, collect_date: Date.current + 1, user: user, post: apples)
          get bookings_path
          assert_select ".booking-card .booking-card-icon img[src*='#{apples.photo.key}']"
          assert_select ".booking-card .fa-basket-shopping", count: 0
        end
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

      context "when the post has a photo" do
        # No CLOUDINARY_URL in tests: cl_image_tag needs a cloud name to build the image URL
        before { Cloudinary.config.cloud_name = "glane-test" }
        after { Cloudinary.config.cloud_name = nil }

        it "shows the photo of the post" do
          apples.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          get booking_path(booking)
          assert_select ".booking-card-icon img[src*='#{apples.photo.key}']"
        end
      end

      it "shows a Message button that sends the donor to the conversations" do
        get booking_path(booking)
        assert_select "form[action='#{conversations_path}'] input[name='conversation[user_b_id]'][value='#{donor.id}']"
        assert_select "form[action='#{conversations_path}'] button", text: /Message/
      end

      it "creates the conversation with the donor on the first click" do
        expect { post conversations_path, params: { conversation: { user_b_id: donor.id } } }
          .to change(Conversation, :count).by(1)
        expect(response).to redirect_to(conversation_path(Conversation.last))
      end

      it "opens the same conversation on the second click" do
        post conversations_path, params: { conversation: { user_b_id: donor.id } }
        conversation = Conversation.last
        expect { post conversations_path, params: { conversation: { user_b_id: donor.id } } }
          .not_to change(Conversation, :count)
        expect(response).to redirect_to(conversation_path(conversation))
      end

      it "shows the donor contact to collect the food" do
        get booking_path(booking)
        expect(response.body).to include("3 chemin du Moulin", "tel:0400000005")
      end

      it "keeps the Réservations tab highlighted in the bottom navbar" do
        get booking_path(booking)
        expect(response.body).to include('class="bottom-navbar-item active" href="/bookings"')
      end

      it "shows my message" do
        get booking_path(booking)
        expect(response.body).to include("Vers 11h")
      end

      describe "route map" do
        # RouteMap is tested on its own (spec/services/route_map_spec.rb): here we only fake its answer
        def fake_route_map(url)
          allow(RouteMap).to receive(:new).and_return(instance_double(RouteMap, image_url: url))
        end

        it "shows the map of the route, linked to the directions" do
          fake_route_map("https://api.mapbox.com/fake-route.png")
          get booking_path(booking)
          # Same link as the "Itinéraire" button (Google Maps)
          assert_select "a[href*='google.com/maps'] img[src='https://api.mapbox.com/fake-route.png'][alt=?]",
                        "Itinéraire vers Les Jardins"
        end

        it "shows no image when there is no map (no coordinates, Mapbox down...)" do
          fake_route_map(nil)
          get booking_path(booking)
          expect(response).to have_http_status(:ok)
          assert_select "img.booking-show-map", count: 0
        end

        it "does not ask for a map once the booking is collected" do
          booking.update!(done: true)
          allow(RouteMap).to receive(:new)
          get booking_path(booking)
          expect(RouteMap).not_to have_received(:new)
        end
      end

      it "no longer shows the Retrait prévu badge" do
        get booking_path(booking)
        expect(response.body).not_to include("Retrait prévu")
      end

      it "shows Retirée next to the date once the booking is collected" do
        booking.update!(done: true)
        get booking_path(booking)
        assert_select ".booking-show-infos .text-success", text: /Retirée/
      end

      it "does not show the booking of another user" do
        other_booking = Booking.create!(quantity: 2, collect_date: Date.current + 1, user: donor, post: apples)
        get booking_path(other_booking)
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "editing a booking" do
    let(:booking) { Booking.create!(quantity: 3, collect_date: Date.current + 1, user: user, post: apples) }

    it "redirects to the login page when signed out" do
      get edit_booking_path(booking)
      expect(response).to redirect_to(new_user_session_path)
    end

    context "when signed in" do
      before { sign_in user }

      it "displays the form with my booking" do
        get edit_booking_path(booking)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Modifier ma réservation", "Enregistrer les modifications")
      end

      it "updates the quantity and the collect date" do
        patch booking_path(booking), params: { booking: { quantity: 5, collect_date: Date.current + 2 } }
        expect(booking.reload.quantity).to eq(5)
        expect(booking.collect_date).to eq(Date.current + 2)
      end

      it "redirects to the booking with a success message" do
        patch booking_path(booking), params: { booking: { quantity: 5 } }
        expect(response).to redirect_to(booking_path(booking))
        expect(flash[:notice]).to eq("Votre réservation a bien été modifiée.")
      end

      it "displays the form again with the error" do
        patch booking_path(booking), params: { booking: { quantity: 99 } }
        expect(response).to have_http_status(422)
        expect(booking.reload.quantity).to eq(3)
      end

      it "does not change the booking of another user" do
        other_booking = Booking.create!(quantity: 2, collect_date: Date.current + 1, user: donor, post: apples)
        patch booking_path(other_booking), params: { booking: { quantity: 5 } }
        expect(response).to have_http_status(:not_found)
        expect(other_booking.reload.quantity).to eq(2)
      end

      it "does not change a booking already collected" do
        booking.update!(done: true)
        patch booking_path(booking), params: { booking: { quantity: 5 } }
        expect(response).to redirect_to(booking_path(booking))
        expect(booking.reload.quantity).to eq(3)
      end
    end
  end

  describe "cancelling a booking" do
    let!(:booking) { Booking.create!(quantity: 3, collect_date: Date.current + 1, user: user, post: apples) }

    it "does not cancel when signed out" do
      expect { delete booking_path(booking) }.not_to change(Booking, :count)
    end

    context "when signed in" do
      before { sign_in user }

      it "shows the edit and cancel links on the booking page" do
        get booking_path(booking)
        expect(response.body).to include("Modifier la réservation", "Annuler la réservation")
      end

      it "deletes my booking" do
        expect { delete booking_path(booking) }.to change(Booking, :count).by(-1)
      end

      it "redirects to my bookings with a success message" do
        delete booking_path(booking)
        expect(response).to redirect_to(bookings_path)
        expect(flash[:notice]).to eq("Votre réservation a bien été annulée.")
      end

      it "makes the quantity available again on the post" do
        expect { delete booking_path(booking) }.to change { apples.available_quantity }.from(9).to(12)
      end

      it "does not cancel the booking of another user" do
        other_booking = Booking.create!(quantity: 2, collect_date: Date.current + 1, user: donor, post: apples)
        expect { delete booking_path(other_booking) }.not_to change(Booking, :count)
      end

      it "does not cancel a booking already collected" do
        booking.update!(done: true)
        expect { delete booking_path(booking) }.not_to change(Booking, :count)
      end

      it "hides the edit and cancel links on a booking already collected" do
        booking.update!(done: true)
        get booking_path(booking)
        expect(response.body).not_to include("Annuler la réservation")
      end
    end
  end

  describe "marking a booking as collected" do
    let!(:booking) { Booking.create!(quantity: 3, collect_date: Date.current + 1, user: user, post: apples) }

    it "does not mark the booking when signed out" do
      patch mark_as_done_booking_path(booking)
      expect(response).to redirect_to(new_user_session_path)
      expect(booking.reload.done).to be(false)
    end

    context "when signed in as the donor" do
      before { sign_in donor }

      it "shows the button under the booking on my posts page" do
        get my_posts_posts_path
        expect(response.body).to include("Marquer comme retiré")
      end

      it "marks the booking as collected" do
        patch mark_as_done_booking_path(booking)
        expect(booking.reload.done).to be(true)
      end

      it "redirects to my posts with a success message" do
        patch mark_as_done_booking_path(booking)
        expect(response).to redirect_to(my_posts_posts_path)
        expect(flash[:notice]).to eq("Réservation marquée comme retirée.")
      end

      it "goes back to the post page when clicked from there" do
        patch mark_as_done_booking_path(booking), headers: { "HTTP_REFERER" => "http://www.example.com#{post_path(apples)}" }
        expect(response).to redirect_to(post_path(apples))
      end
    end
  end

  describe "marking a booking as not collected" do
    let!(:booking) { Booking.create!(quantity: 3, collect_date: Date.current + 1, user: user, post: apples, done: true) }

    it "does not change the booking when signed out" do
      patch mark_as_not_done_booking_path(booking)
      expect(response).to redirect_to(new_user_session_path)
      expect(booking.reload.done).to be(true)
    end

    context "when signed in as the donor" do
      before { sign_in donor }

      it "shows the button under the collected booking on my posts page" do
        get my_posts_posts_path
        assert_select "button.btn-icon[aria-label='Annuler le retrait']"
      end

      it "marks the booking as not collected" do
        patch mark_as_not_done_booking_path(booking)
        expect(booking.reload.done).to be(false)
      end

      it "redirects to my posts with a success message" do
        patch mark_as_not_done_booking_path(booking)
        expect(response).to redirect_to(my_posts_posts_path)
        expect(flash[:notice]).to eq("Retrait annulé.")
      end

      it "puts a finished post back in the En cours tab" do
        booking.update!(quantity: apples.quantity)
        expect(apples.reload.finished?).to be(true)
        patch mark_as_not_done_booking_path(booking)
        expect(apples.reload.finished?).to be(false)
        get my_posts_posts_path
        expect(response.body).to include("Marquer comme retiré", "Aucun don terminé")
      end
    end

    context "when signed in as someone else" do
      before { sign_in user }

      it "does not change the booking" do
        patch mark_as_not_done_booking_path(booking)
        expect(booking.reload.done).to be(true)
      end

      it "redirects to my posts with an error message" do
        patch mark_as_not_done_booking_path(booking)
        expect(response).to redirect_to(my_posts_posts_path)
        expect(flash[:alert]).to eq("Action non autorisée.")
      end
    end
  end
end
