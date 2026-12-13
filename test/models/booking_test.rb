require "test_helper"

class BookingTest < ActiveSupport::TestCase
  test "creates passengers through nested attributes" do
    booking = Booking.new(flight: flights(:evening), passengers_attributes: [
      { name: "Grace Hopper", email: "grace@example.com" },
      { name: "Alan Turing", email: "alan@example.com" }
    ])
    assert_difference("Passenger.count", 2) { booking.save! }
  end

  test "needs at least one passenger" do
    booking = Booking.new(flight: flights(:evening))
    assert_not booking.valid?
    assert_includes booking.errors.full_messages, "Passengers must include at least one person"
  end

  test "passengers need a name and a real looking email" do
    passenger = Passenger.new(booking: bookings(:trip), name: "", email: "nope")
    assert_not passenger.valid?
    assert_includes passenger.errors.full_messages, "Name can't be blank"
    assert_includes passenger.errors.full_messages, "Email is invalid"
  end
end
