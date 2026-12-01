require "rails_helper"

RSpec.describe "Posts", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(email: "test@example.com", password: "password") }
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
      other_user = User.create!(email: "other@example.com", password: "password")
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
end
