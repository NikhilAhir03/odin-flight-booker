class Flight < ApplicationRecord
  belongs_to :departure_airport, class_name: "Airport", inverse_of: :departing_flights
  belongs_to :arrival_airport, class_name: "Airport", inverse_of: :arriving_flights
  has_many :bookings, dependent: :destroy

  validates :start_time, presence: true
  validates :duration, presence: true, numericality: { only_integer: true, greater_than: 0 }

  # Every date that has at least one flight, for the date dropdown.
  def self.available_dates
    order(:start_time).pluck(:start_time).map(&:to_date).uniq
  end

  # Flights between two airports (by code) on one day, earliest first.
  def self.search(departure_code:, arrival_code:, date:)
    day = Date.parse(date.to_s)
    where(departure_airport: Airport.where(code: departure_code),
          arrival_airport: Airport.where(code: arrival_code),
          start_time: day.all_day)
      .includes(:departure_airport, :arrival_airport)
      .order(:start_time)
  rescue Date::Error
    none
  end

  def arrival_time
    start_time + duration.minutes
  end

  def duration_text
    hours, minutes = duration.divmod(60)
    "#{hours}h #{minutes.to_s.rjust(2, '0')}m"
  end
end
