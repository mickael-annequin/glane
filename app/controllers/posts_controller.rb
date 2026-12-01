class PostsController < ApplicationController
  def index
    @posts = Post.where(limit_date: Date.current..).select { |post| post.available_quantity.positive? }
  end

  def my_posts
    @posts = current_user.posts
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
