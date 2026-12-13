class FlightsController < ApplicationController
  def index
    @airports = Airport.order(:code)
    @dates = Flight.available_dates
    @num_tickets = params.fetch(:num_tickets, 1).to_i.clamp(1, 4)

    return unless searching?

    @flights = Flight.search(departure_code: params[:departure_code],
                             arrival_code: params[:arrival_code],
                             date: params[:date])
  end

  private
    def searching?
      params.values_at(:departure_code, :arrival_code, :date).all?(&:present?)
    end
end
