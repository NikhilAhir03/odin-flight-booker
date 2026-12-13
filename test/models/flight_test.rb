require "test_helper"

class FlightTest < ActiveSupport::TestCase
  test "flights and airports know about each other" do
    flight = flights(:morning)
    assert_equal airports(:sfo), flight.departure_airport
    assert_equal airports(:jfk), flight.arrival_airport
    assert_includes airports(:sfo).departing_flights, flight
    assert_includes airports(:jfk).arriving_flights, flight
  end

  test "searches by airport codes and date" do
    date = 1.day.from_now.to_date.iso8601
    results = Flight.search(departure_code: "SFO", arrival_code: "JFK", date: date)
    assert_equal [ flights(:morning), flights(:evening) ], results.to_a
  end

  test "a search on the wrong day or route finds nothing" do
    date = 2.days.from_now.to_date.iso8601
    assert_empty Flight.search(departure_code: "SFO", arrival_code: "JFK", date: date)
    assert_empty Flight.search(departure_code: "SFO", arrival_code: "JFK", date: "not a date")
  end

  test "lists each date that has flights once" do
    assert_equal [ 1.day.from_now.to_date, 2.days.from_now.to_date ], Flight.available_dates
  end

  test "works out arrival time and a readable duration" do
    flight = flights(:morning)
    assert_equal flight.start_time + 330.minutes, flight.arrival_time
    assert_equal "5h 30m", flight.duration_text
  end
end
