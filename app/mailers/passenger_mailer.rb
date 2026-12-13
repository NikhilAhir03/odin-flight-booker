class PassengerMailer < ApplicationMailer
  def confirmation_email
    @passenger = params[:passenger]
    @flight = @passenger.booking.flight
    mail(to: @passenger.email, subject: "You have booked your ticket")
  end
end
