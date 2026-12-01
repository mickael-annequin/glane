class BookingsController < ApplicationController
  def index
    bookings = current_user.bookings.includes(post: :user).order(:collect_date)
    @upcoming_bookings = bookings.where(done: false)
    @past_bookings = bookings.where(done: true)
  end
end
