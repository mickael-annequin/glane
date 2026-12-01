class BookingsController < ApplicationController
  # Only the form needs a post: the list of my bookings has no post in its URL
  before_action :set_post, only: [:new, :create]
  before_action :check_post_can_be_booked, only: [:new, :create]

  def index
    bookings = current_user.bookings.includes(post: :user).order(:collect_date)
    @upcoming_bookings = bookings.where(done: false)
    @past_bookings = bookings.where(done: true)
  end

  def show
    # Only look in my own bookings: someone else's booking gives a 404
    @booking = current_user.bookings.find(params[:id])
  end

  def new
    @booking = Booking.new
  end

  def create
    @booking = Booking.new(booking_params)
    @booking.post = @post
    @booking.user = current_user
    if @booking.save
      redirect_to post_path(@post), notice: "Votre réservation a bien été enregistrée."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end

  def check_post_can_be_booked
    if @post.user == current_user
      redirect_to post_path(@post), alert: "Vous ne pouvez pas réserver votre propre annonce."
    elsif @post.limit_date < Date.current || !@post.available_quantity.positive?
      redirect_to post_path(@post), alert: "Cette annonce n'est plus disponible."
    end
  end

  def booking_params
    params.require(:booking).permit(:quantity, :collect_date, :message)
  end
end
