class PostsController < ApplicationController
  def index
    # Only keep a category that exists: an unknown one shows every post
    @category = params[:category] if Post::CATEGORIES.include?(params[:category])

    posts = Post.where(limit_date: Date.current..)
    posts = posts.where(category: @category) if @category
    @posts = posts.select { |post| post.available_quantity.positive? }
  end

  def show
    @post = Post.find(params[:id])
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

  private

  def post_params
    params.require(:post).permit(:name, :category, :quantity, :unit, :limit_date, :detail, :other)
  end
end
