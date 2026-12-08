class PostsController < ApplicationController
  before_action :set_post, only: %i[show edit update destroy]
  before_action :check_author, only: %i[edit update destroy]

  def index
    # Only keep a category that exists: an unknown one shows every post
    @category = params[:category] if Post::CATEGORIES.include?(params[:category])

    # with_attached_photo loads all the photos at once, instead of one SQL query per card
    posts = Post.with_attached_photo.where(limit_date: Date.current..).order(:limit_date)
    posts = posts.where(category: @category) if @category
    @posts = posts.select { |post| post.available_quantity.positive? }
  end

  def my_posts
    posts = current_user.posts.with_attached_photo.includes(bookings: :user).order(:limit_date)
    @ongoing_posts = posts.reject { |post| post.finished? }
    @finished_posts = posts.select { |post| post.collected_quantity.positive? }
  end

  def show
  end

  def new
    @post = Post.new
  end

  def create
    @post = Post.new(post_params)
    @post.user = current_user
    if @post.save
      redirect_to post_path(@post), notice: "Votre annonce a bien été publiée."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @post.update(post_params)
      redirect_to post_path(@post), notice: "Votre annonce a bien été modifiée."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @post.destroy
      redirect_to my_posts_posts_path, notice: "Votre annonce a bien été supprimée.", status: :see_other
    else
      redirect_to post_path(@post), alert: "Cette annonce a des réservations : vous ne pouvez pas la supprimer.",
                                    status: :see_other
    end
  end

  private

  def set_post
    @post = Post.find(params[:id])
  end

  # Only the author of a post can edit or delete it
  def check_author
    return if @post.user == current_user

    redirect_to post_path(@post), alert: "Vous n'êtes pas l'auteur de cette annonce.", status: :see_other
  end

  def post_params
    params.require(:post).permit(:name, :category, :quantity, :unit, :limit_date, :detail, :other, :photo)
  end
end
