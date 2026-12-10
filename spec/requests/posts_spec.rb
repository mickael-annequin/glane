require "rails_helper"

RSpec.describe "Posts", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(email: "test@example.com", password: "password", name: "Le Panier Partagé", address: "12 rue de la République, Lyon", phone: "0400000001") }
  let(:valid_params) do
    { name: "Pommes", category: "🍇 Fruits et légumes", quantity: 12, unit: "kg", limit_date: Date.current }
  end

  context "when signed out" do
    it "redirects the form to the login page" do
      get new_post_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "does not create a post" do
      expect { post posts_path, params: { post: valid_params } }.not_to change(Post, :count)
    end
  end

  context "when signed in" do
    before { sign_in user }

    it "displays the form" do
      get new_post_path
      expect(response.body).to include("Publier un don")
    end

    it "displays the form in 3 steps" do
      get new_post_path
      assert_select "form[data-controller='steps'] [data-steps-target='step']", count: 3
      expect(response.body).to include("Étape 1 sur 3", "Suivant", "Retour")
    end

    it "prepares a hidden red message for each required field, shown on Suivant" do
      get new_post_path
      assert_select "[data-steps-target='field']", count: 4
      assert_select "[data-steps-target='field'] [data-steps-error].d-none.text-danger", count: 4
      expect(response.body).to include("Indiquez le nom du produit.", "Choisissez une catégorie.",
                                       "Indiquez un nombre entier entre 1 et 999 999.", "Indiquez une date limite.")
    end

    it "does not add a second message to a field when the server already shows one" do
      post posts_path, params: { post: valid_params.merge(limit_date: "") }
      assert_select "[data-steps-error]", text: "Indiquez une date limite.", count: 0
      assert_select "[data-steps-error]", count: 3
      expect(response.body).to include("Indiquez une date limite.") # the server message
    end

    it "displays the photo upload area in the first step" do
      get new_post_path
      assert_select "[data-steps-target='step']" do |steps|
        assert_select steps.first, "label.photo-upload[for='post_photo']", text: /Ajouter une photo\s+Facultatif/
      end
    end

    it "creates a post for the current user" do
      expect { post posts_path, params: { post: valid_params } }.to change(user.posts, :count).by(1)
    end

    it "redirects to the new post" do
      post posts_path, params: { post: valid_params }
      expect(response).to redirect_to(post_path(Post.last))
    end

    it "ignores a user_id sent in the params" do
      other_user = User.create!(email: "other@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot, Lyon", phone: "0400000002")
      post posts_path, params: { post: valid_params.merge(user_id: other_user.id) }
      expect(Post.last.user).to eq(user)
    end

    it "displays the camera button to add a photo" do
      get new_post_path
      expect(response.body).to include(%(for="post_photo"), "fa-camera")
    end

    it "creates a post with a photo" do
      post posts_path, params: { post: valid_params.merge(photo: fixture_file_upload("photo.png", "image/png")) }
      expect(Post.last.photo).to be_attached
    end

    it "does not create an invalid post" do
      expect { post posts_path, params: { post: valid_params.merge(name: "") } }.not_to change(Post, :count)
    end

    it "displays the form again with the error" do
      post posts_path, params: { post: valid_params.merge(name: "") }
      expect(response).to have_http_status(422)
      expect(response.body).to include("Indiquez le nom du produit.", "1 champ à corriger.")
    end
  end

  describe "GET /posts" do
    let!(:apples) { Post.create!(valid_params.merge(user: user)) }

    it "redirects to the login page when signed out" do
      get posts_path
      expect(response).to redirect_to(new_user_session_path)
    end

    context "when signed in" do
      before { sign_in user }

      it "displays the post with a link to its page" do
        get posts_path
        date = I18n.l(apples.limit_date, format: :short, locale: :fr)
        # squish turns the line breaks and spaces of the HTML into single spaces
        expect(response.body.squish).to include("Pommes · 12 kg disponibles", post_path(apples), "À récupérer avant le #{date}")
        # The category carousel shows every category, so we look inside the card only
        assert_select ".surplus-card-category", text: "Fruits et légumes"
      end

      it "displays the category emoji on a card without photo" do
        get posts_path
        assert_select ".surplus-card-icon", text: "🍇"
      end

      context "when the post has a photo" do
        # No CLOUDINARY_URL in tests: cl_image_tag needs a cloud name to build the image URL
        before { Cloudinary.config.cloud_name = "glane-test" }
        after { Cloudinary.config.cloud_name = nil }

        it "displays the photo on the card instead of the emoji" do
          apples.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          get posts_path
          assert_select ".surplus-card-icon img[src*='#{apples.photo.key}']"
          assert_select ".surplus-card-icon", text: ""
        end
      end

      it "hides an expired post" do
        apples.update!(limit_date: Date.yesterday)
        get posts_path
        expect(response.body).not_to include("Pommes")
      end

      it "hides a fully booked post" do
        apples.bookings.create!(user: user, quantity: 12, collect_date: Date.current)
        get posts_path
        expect(response.body).not_to include("Pommes")
      end

      it "displays the closest limit date first" do
        apples.update!(limit_date: Date.current + 5)
        Post.create!(valid_params.merge(name: "Carottes", limit_date: Date.current + 1, user: user))
        get posts_path
        expect(response.body.index("Carottes")).to be < response.body.index("Pommes")
      end

      context "with the category filter" do
        let!(:bread) { Post.create!(valid_params.merge(name: "Baguettes", category: "🥖 Boulangerie", user: user)) }

        it "displays every category with Tout" do
          get posts_path
          expect(response.body).to include("Pommes", "Baguettes")
        end

        it "only displays the posts of the selected category" do
          get posts_path(category: "🥖 Boulangerie")
          expect(response.body).to include("Baguettes")
          expect(response.body).not_to include("Pommes")
        end

        it "displays every post when the category is unknown" do
          get posts_path(category: "Jouets")
          expect(response.body).to include("Pommes", "Baguettes")
        end

        it "displays the closest limit date first inside a category" do
          bread.update!(limit_date: Date.current + 5)
          Post.create!(valid_params.merge(name: "Croissants", category: "🥖 Boulangerie", limit_date: Date.current + 1, user: user))
          get posts_path(category: "🥖 Boulangerie")
          expect(response.body.index("Croissants")).to be < response.body.index("Baguettes")
        end

        it "keeps the scroll position when a category is clicked" do
          get posts_path
          assert_select 'meta[name="turbo-refresh-method"][content="morph"]'
          assert_select 'meta[name="turbo-refresh-scroll"][content="preserve"]'
          assert_select '.category-carousel-btn[data-turbo-action="replace"]', count: Post::CATEGORIES.size + 1
        end
      end
    end
  end

  describe "GET /posts/my_posts" do
    let(:other_user) do
      User.create!(email: "other@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot, Lyon", phone: "0400000002")
    end
    let!(:apples) { Post.create!(valid_params.merge(user: user)) }

    it "redirects to the login page when signed out" do
      get my_posts_posts_path
      expect(response).to redirect_to(new_user_session_path)
    end

    context "when signed in" do
      before { sign_in user }

      it "displays the user's post with a link to its page" do
        get my_posts_posts_path
        expect(response.body).to include("Mes dons", "Pommes", post_path(apples))
      end

      it "shows the basket icon when the post has no photo" do
        get my_posts_posts_path
        assert_select ".booking-card .booking-card-icon .fa-basket-shopping"
      end

      context "when the post has a photo" do
        # No CLOUDINARY_URL in tests: cl_image_tag needs a cloud name to build the image URL
        before { Cloudinary.config.cloud_name = "glane-test" }
        after { Cloudinary.config.cloud_name = nil }

        it "shows the photo instead of the basket icon" do
          apples.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          get my_posts_posts_path
          assert_select ".booking-card .booking-card-icon img[src*='#{apples.photo.key}']"
          assert_select ".booking-card .fa-basket-shopping", count: 0
        end
      end

      it "lists the bookings of each post" do
        Booking.create!(user: other_user, post: apples, quantity: 1, collect_date: Date.current)
        get my_posts_posts_path
        expect(response.body).to include(ERB::Util.html_escape(other_user.name))
      end

      it "shows a Message button to the structure of each booking" do
        Booking.create!(user: other_user, post: apples, quantity: 1, collect_date: Date.current)
        get my_posts_posts_path
        assert_select "form[action='#{conversations_path}'] input[name='conversation[user_b_id]'][value='#{other_user.id}']"
      end

      it "shows no line and no message under a post without booking" do
        get my_posts_posts_path
        assert_select ".booking-card hr", count: 0
        expect(response.body).not_to include("Pas encore de réservation")
      end

      it "shows the stock and the limit date as badges" do
        apples.update!(limit_date: Date.new(Date.current.year + 1, 12, 19))
        apples.bookings.create!(user: other_user, quantity: 2, collect_date: Date.current)
        get my_posts_posts_path
        assert_select ".booking-card .badge.post-show-quantity", text: "10 / 12\u00A0kg disponibles"
        assert_select ".booking-card .badge.post-show-date", text: "Avant le 19 déc."
      end

      it "shows Modifier as a round icon button" do
        get my_posts_posts_path
        assert_select "a.btn-icon[aria-label='Modifier'][href='#{edit_post_path(apples)}']"
      end

      it "shows Don en cours with the other badges, under the name, in the Terminés tab" do
        apples.bookings.create!(user: other_user, quantity: 6, collect_date: Date.current, done: true)
        get my_posts_posts_path
        assert_select ".my-posts-info .badge.my-posts-status", text: "Don en cours"
      end

      it "separates two bookings of the same post with a line" do
        apples.bookings.create!(user: other_user, quantity: 1, collect_date: Date.current)
        apples.bookings.create!(user: other_user, quantity: 2, collect_date: Date.current)
        get my_posts_posts_path
        assert_select ".booking-card .border-bottom", count: 1
      end

      it "hides the posts of other users" do
        Post.create!(valid_params.merge(name: "Carottes", user: other_user))
        get my_posts_posts_path
        expect(response.body).not_to include("Carottes")
      end

      it "keeps an expired post" do
        apples.update!(limit_date: Date.yesterday)
        get my_posts_posts_path
        expect(response.body).to include("Pommes")
      end

      it "keeps a fully booked post" do
        apples.bookings.create!(user: other_user, quantity: 12, collect_date: Date.current)
        get my_posts_posts_path
        expect(response.body).to include("Pommes")
      end

      it "is linked from the bottom navbar" do
        get posts_path
        expect(response.body).to include(%(href="#{my_posts_posts_path}"))
      end

      it "shows the En cours and Terminés tabs" do
        get my_posts_posts_path
        expect(response.body).to include("En cours", "Terminés")
      end

      it "shows a post without booking only in the En cours tab" do
        get my_posts_posts_path
        expect(response.body).to include("Pommes", "Aucun don terminé")
      end

      it "shows a booking waiting to be collected with a round check button" do
        apples.bookings.create!(user: other_user, quantity: 2, collect_date: Date.current)
        get my_posts_posts_path
        assert_select "button.btn-icon.btn-outline-primary[aria-label='Marquer comme retiré'] .fa-check"
      end

      it "shows a partly collected post in both tabs with its stock" do
        apples.bookings.create!(user: other_user, quantity: 6, collect_date: Date.current, done: true)
        apples.bookings.create!(user: other_user, quantity: 2, collect_date: Date.current)
        get my_posts_posts_path
        expect(response.body).to include("Marquer comme retiré", "Don en cours", "4 / 12\u00A0kg disponibles")
      end

      it "shows a fully collected post as finished with who collected it" do
        apples.bookings.create!(user: other_user, quantity: 12, collect_date: Date.current, done: true)
        get my_posts_posts_path
        expect(response.body.squish).to include("Tout est parti", ERB::Util.html_escape(other_user.name), "12 kg · Retiré")
        expect(response.body).to include("Aucun don en cours")
      end
    end
  end

  describe "GET /posts/:id" do
    let(:donor) do
      User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005")
    end
    let(:carrots) do
      Post.create!(name: "Carottes", category: "🍇 Fruits et légumes", quantity: 40, unit: "kg",
                   limit_date: Date.new(Date.current.year + 1, 12, 3), user: donor)
    end

    it "redirects to the login page when signed out" do
      get post_path(carrots)
      expect(response).to redirect_to(new_user_session_path)
    end

    context "when signed in" do
      before { sign_in user }

      it "displays the post and its donor" do
        get post_path(carrots)
        expect(response.body).to include("Carottes", "Les Jardins", "3 chemin du Moulin")
      end

      it "displays the quantity that is left" do
        carrots.bookings.create!(user: user, quantity: 25, collect_date: Date.current)
        get post_path(carrots)
        expect(response.body).to include("15\u00A0kg disponibles")
      end

      it "displays the limit date in French" do
        get post_path(carrots)
        expect(response.body).to include("Avant le 3 déc.")
      end

      it "links to the list of posts" do
        get post_path(carrots)
        expect(response.body).to include(%(href="#{posts_path}"))
      end

      it "displays the basket icon when the post has no photo" do
        get post_path(carrots)
        expect(response.body).to include("fa-basket-shopping")
      end

      it "displays the donor's initials when it has no logo" do
        get post_path(carrots)
        assert_select ".post-show-initials", text: "LJ"
      end

      context "when the donor has a logo" do
        # No CLOUDINARY_URL in tests: cl_image_tag needs a cloud name to build the image URL
        before { Cloudinary.config.cloud_name = "glane-test" }
        after { Cloudinary.config.cloud_name = nil }

        it "displays the logo instead of the initials" do
          donor.logo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          get post_path(carrots)
          assert_select "img.post-show-initials[src*='#{donor.logo.key}']"
          assert_select "span.post-show-initials", count: 0
        end
      end

      context "when the post has a photo" do
        # No CLOUDINARY_URL in tests: cl_image_tag needs a cloud name to build the image URL
        before { Cloudinary.config.cloud_name = "glane-test" }
        after { Cloudinary.config.cloud_name = nil }

        it "displays the photo" do
          carrots.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          get post_path(carrots)
          expect(response.body).to include(carrots.photo.key, %(alt="Carottes"))
        end

        it "opens the photo bigger in a modal when it is clicked" do
          carrots.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          get post_path(carrots)
          assert_select "button[data-bs-target='#photo-modal'] img[src*='#{carrots.photo.key}']"
          assert_select "#photo-modal img.post-show-photo-big[src*='#{carrots.photo.key}']"
        end

        it "cuts the photo of the band to its shape, keeping the interesting part" do
          carrots.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          get post_path(carrots)
          assert_select ".post-show-visual img.post-show-photo[src*='c_fill,g_auto,h_390,w_800']"
        end

        it "shows the whole photo in the modal, without cutting it" do
          carrots.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          get post_path(carrots)
          assert_select "#photo-modal img.post-show-photo-big[src*='c_limit,h_1200,w_1200']"
        end
      end

      it "has no photo modal when the post has no photo" do
        get post_path(carrots)
        assert_select "#photo-modal", count: 0
      end

      it "hides the description when it is empty" do
        get post_path(carrots)
        expect(response.body).not_to include("Description")
      end

      it "works when the donor has not filled in their profile" do
        donor.update_columns(name: nil, address: nil)
        get post_path(carrots)
        expect(response).to have_http_status(:ok)
      end

      it "does not show the booking follow-up to another structure" do
        get post_path(carrots)
        expect(response.body).not_to include("Suivi des réservations")
      end

      it "shows the booking button, not the edit button" do
        get post_path(carrots)
        expect(response.body).to include(new_post_booking_path(carrots))
        expect(response.body).not_to include(edit_post_path(carrots))
      end

      it "returns a 404 when the post does not exist" do
        get post_path(id: 0)
        expect(response).to have_http_status(:not_found)
      end
    end

    context "when signed in as the donor" do
      before { sign_in donor }

      it "shows the edit button, not the booking button" do
        get post_path(carrots)
        expect(response.body).to include(edit_post_path(carrots))
        expect(response.body).not_to include(new_post_booking_path(carrots))
      end

      it "shows no booking follow-up and no message when there is no booking" do
        get post_path(carrots)
        expect(response.body).not_to include("Suivi des réservations", "Aucune réservation")
      end

      it "shows a booking to collect with its date and a round check button" do
        carrots.bookings.create!(user: user, quantity: 5, collect_date: Date.current)
        get post_path(carrots)
        expect(response.body.squish).to include("Suivi des réservations", "Le Panier Partagé", "5 kg · retrait")
        assert_select "button.btn-icon[aria-label='Marquer comme retiré'] .fa-check"
      end

      it "shows a collected booking greyed, with Retiré and a round undo button" do
        carrots.bookings.create!(user: user, quantity: 5, collect_date: Date.current, done: true)
        get post_path(carrots)
        expect(response.body.squish).to include("5 kg · Retiré")
        assert_select ".opacity-75", text: /Retiré/
        assert_select "button.btn-icon[aria-label='Annuler le retrait'] .fa-rotate-left"
      end

      it "shows all bookings in one card, the ones to collect first" do
        carrots.bookings.create!(user: user, quantity: 5, collect_date: Date.current, done: true)
        carrots.bookings.create!(user: user, quantity: 3, collect_date: Date.current)
        get post_path(carrots)
        body = response.body.squish
        expect(body.index("3 kg · retrait")).to be < body.index("5 kg · Retiré")
        expect(response.body).not_to include("Réservés", "Récupérés")
      end

      it "draws a line between two bookings, not after the last one" do
        carrots.bookings.create!(user: user, quantity: 5, collect_date: Date.current, done: true)
        carrots.bookings.create!(user: user, quantity: 3, collect_date: Date.current)
        get post_path(carrots)
        assert_select ".border-bottom.pb-2", count: 1
      end

      it "shows a Message button to the structure of a booking waiting to be collected" do
        carrots.bookings.create!(user: user, quantity: 5, collect_date: Date.current)
        get post_path(carrots)
        assert_select "form[action='#{conversations_path}'] input[name='conversation[user_b_id]'][value='#{user.id}']"
      end

      it "shows a Message button to the structure of a collected booking" do
        carrots.bookings.create!(user: user, quantity: 5, collect_date: Date.current, done: true)
        get post_path(carrots)
        assert_select "form[action='#{conversations_path}'] input[name='conversation[user_b_id]'][value='#{user.id}']"
      end

      it "shows one Message button per structure that booked" do
        other_user = User.create!(email: "other@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot, Lyon", phone: "0400000002")
        carrots.bookings.create!(user: user, quantity: 5, collect_date: Date.current)
        carrots.bookings.create!(user: other_user, quantity: 3, collect_date: Date.current)
        get post_path(carrots)
        assert_select "form[action='#{conversations_path}']", count: 2
        assert_select "input[name='conversation[user_b_id]'][value='#{other_user.id}']"
      end
    end
  end

  describe "edit and delete a post" do
    let(:other_user) do
      User.create!(email: "other@example.com", password: "password", name: "L'Escale", address: "45 avenue Berthelot, Lyon", phone: "0400000002")
    end
    let!(:apples) { Post.create!(valid_params.merge(user: user)) }

    def update_post(params)
      patch post_path(apples), params: { post: params }
    end

    context "when signed out" do
      it "redirects the edit form to the login page" do
        get edit_post_path(apples)
        expect(response).to redirect_to(new_user_session_path)
      end

      it "does not update the post" do
        update_post(name: "Poires")
        expect(apples.reload.name).to eq("Pommes")
      end

      it "does not delete the post" do
        expect { delete post_path(apples) }.not_to change(Post, :count)
      end
    end

    context "when signed in as the author" do
      before { sign_in user }

      it "displays the form with the post" do
        get edit_post_path(apples)
        expect(response.body).to include("Enregistrer les modifications", %(value="Pommes"))
      end

      it "keeps the edit form on one page, without steps" do
        get edit_post_path(apples)
        assert_select "form[data-controller='steps']", count: 0
        expect(response.body).not_to include("Suivant")
      end

      it "does not check the fields step by step on the edit form" do
        get edit_post_path(apples)
        assert_select "[data-steps-target='field'], [data-steps-error]", count: 0
      end

      it "updates the post and shows a message" do
        update_post(name: "Poires", quantity: 20)
        expect(apples.reload).to have_attributes(name: "Poires", quantity: 20)
        expect(response).to redirect_to(post_path(apples))
        follow_redirect!
        expect(response.body).to include("Votre annonce a bien été modifiée.")
      end

      it "displays the camera button on the edit form" do
        get edit_post_path(apples)
        expect(response.body).to include(%(for="post_photo"), "fa-camera")
      end

      context "when the post already has a photo" do
        # No CLOUDINARY_URL in tests: cl_image_tag needs a cloud name to build the image URL
        before { Cloudinary.config.cloud_name = "glane-test" }
        after { Cloudinary.config.cloud_name = nil }

        it "shows the current photo in the camera button" do
          apples.photo.attach(io: File.open(file_fixture("photo.png")), filename: "photo.png")
          get edit_post_path(apples)
          assert_select ".photo-button img[src*='#{apples.photo.key}']"
        end
      end

      it "adds a photo to the post" do
        update_post(photo: fixture_file_upload("photo.png", "image/png"))
        expect(apples.reload.photo).to be_attached
      end

      it "displays the form again with the error" do
        update_post(name: "")
        expect(response).to have_http_status(422)
        expect(response.body).to include("Indiquez le nom du produit.")
      end

      it "ignores a user_id sent in the params" do
        update_post(user_id: other_user.id)
        expect(apples.reload.user).to eq(user)
      end

      it "deletes the post and redirects to my posts" do
        expect { delete post_path(apples) }.to change(Post, :count).by(-1)
        expect(response).to redirect_to(my_posts_posts_path)
        follow_redirect!
        expect(response.body).to include("Votre annonce a bien été supprimée.")
      end

      it "does not delete a post with bookings" do
        apples.bookings.create!(user: other_user, quantity: 5, collect_date: Date.current)
        expect { delete post_path(apples) }.not_to change { [Post.count, Booking.count] }
        follow_redirect!
        expect(response.body).to include("Cette annonce a des réservations")
      end

      it "shows the delete button with a confirmation" do
        get post_path(apples)
        expect(response.body).to include('data-turbo-method="delete"', "Voulez-vous vraiment supprimer cette annonce ?")
      end
    end

    context "when signed in as another user" do
      before { sign_in other_user }

      it "refuses the edit form" do
        get edit_post_path(apples)
        expect(response).to redirect_to(post_path(apples))
      end

      it "does not update the post" do
        update_post(name: "Poires")
        expect(apples.reload.name).to eq("Pommes")
        expect(response).to redirect_to(post_path(apples))
      end

      it "does not delete the post" do
        expect { delete post_path(apples) }.not_to change(Post, :count)
        expect(response).to redirect_to(post_path(apples))
      end

      it "does not show the delete button" do
        get post_path(apples)
        expect(response.body).not_to include("Supprimer")
      end
    end
  end
end
