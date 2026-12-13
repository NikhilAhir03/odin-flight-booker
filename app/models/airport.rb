class Airport < ApplicationRecord
  has_many :departing_flights, class_name: "Flight", foreign_key: :departure_airport_id,
                               inverse_of: :departure_airport, dependent: :destroy
  has_many :arriving_flights, class_name: "Flight", foreign_key: :arrival_airport_id,
                              inverse_of: :arrival_airport, dependent: :destroy

  validates :code, presence: true, uniqueness: true, format: { with: /\A[A-Z]{3}\z/, message: "must be three capital letters" }
  validates :city, presence: true

  def label
    "#{code} - #{city}"
  end
end
