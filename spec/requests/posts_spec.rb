require "rails_helper"

RSpec.describe "Posts", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(email: "test@example.com", password: "password", name: "Le Panier Partagé", address: "12 rue de la République, Lyon", phone: "0400000001") }
  let(:valid_params) do
    { name: "Pommes", category: "Fruits et légumes", quantity: 12, unit: "kg", limit_date: Date.current }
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
      expect(response.body).to include("Publier un surplus")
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
        expect(response.body).to include("Pommes", "Fruits et légumes", "12 kg disponibles", post_path(apples))
        expect(response.body).to include("Avant le #{I18n.l(apples.limit_date, format: :short, locale: :fr)}")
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
    end
  end

  describe "GET /posts/:id" do
    let(:donor) do
      User.create!(email: "donor@example.com", password: "password", name: "Les Jardins", address: "3 chemin du Moulin", phone: "0400000005")
    end
    let(:carrots) do
      Post.create!(name: "Carottes", category: "Fruits et légumes", quantity: 40, unit: "kg",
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
        expect(response.body).to include("15 kg disponibles")
      end

      it "displays the limit date in French" do
        get post_path(carrots)
        expect(response.body).to include("Avant le 3 déc.")
      end

      it "links to the list of posts" do
        get post_path(carrots)
        expect(response.body).to include(%(href="#{posts_path}"))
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
    end
  end
end
