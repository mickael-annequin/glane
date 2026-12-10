class BookingsController < ApplicationController
  # Only the form needs a post: the list of my bookings has no post in its URL
  before_action :set_post, only: %i[new create]
  before_action :check_post_can_be_booked, only: %i[new create]
  # Only look in my own bookings: someone else's booking gives a 404
  before_action :set_booking, only: %i[show edit update destroy]
  before_action :check_booking_can_change, only: %i[edit update destroy]

  def index
    # The photo of each post is loaded at once, instead of one SQL query per card
    bookings = current_user.bookings.includes(post: [:user, { photo_attachment: :blob }]).order(:collect_date)
    @upcoming_bookings = bookings.where(done: false)
    @past_bookings = bookings.where(done: true)
  end

  def show
    # Map of the route to the donor (nil: no map). Not needed once the booking is collected
    return if @booking.done

    @route_map_url = RouteMap.new(from: current_user, to: @booking.post.user).image_url
  end

  def confirmation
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
    redirect_to booking_confirmation_path(@booking), notice: "Votre réservation a bien été enregistrée."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @booking.update(booking_params)
      redirect_to booking_path(@booking), notice: "Votre réservation a bien été modifiée."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @booking.destroy
    redirect_to bookings_path, notice: "Votre réservation a bien été annulée.", status: :see_other
  end
  def mark_as_done
    @booking = Booking.find(params[:id])

    # The button is on "my posts" and on the post page: go back to the page it was clicked on
    if @booking.post.user == current_user
      @booking.update(done: true)
      redirect_back fallback_location: my_posts_posts_path, notice: "Réservation marquée comme retirée."
    else
      redirect_back fallback_location: my_posts_posts_path, alert: "Action non autorisée."
    end
  end

  def mark_as_not_done
    @booking = Booking.find(params[:id])

    if @booking.post.user == current_user
      @booking.update(done: false)
      redirect_back fallback_location: my_posts_posts_path, notice: "Retrait annulé."
    else
      redirect_back fallback_location: my_posts_posts_path, alert: "Action non autorisée."
    end
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end

  def set_booking
    @booking = current_user.bookings.find(params[:id])
  end

  # A booking already collected can't be changed or cancelled
  def check_booking_can_change
    redirect_to booking_path(@booking), alert: "Cette réservation est déjà retirée." if @booking.done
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
