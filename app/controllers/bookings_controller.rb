class BookingsController < ApplicationController
  def new
    @flight = Flight.find(params.expect(:flight_id))
    @booking = @flight.bookings.build
    params.fetch(:num_tickets, 1).to_i.clamp(1, 4).times { @booking.passengers.build }
  end

  def create
    @booking = Booking.new(booking_params)

    if @booking.save
      @booking.passengers.each do |passenger|
        PassengerMailer.with(passenger: passenger).confirmation_email.deliver_later
      end
      redirect_to @booking, notice: "Your flight is booked! A confirmation email is on its way to each passenger."
    else
      @flight = @booking.flight
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @booking = Booking.includes(:passengers, flight: %i[ departure_airport arrival_airport ]).find(params[:id])
  end

  private
    def booking_params
      params.require(:booking).permit(:flight_id, passengers_attributes: %i[ name email ])
    end
end
