require "test_helper"

class BookingsControllerTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  test "the booking form has one set of fields per passenger" do
    get new_booking_url(flight_id: flights(:evening).id, num_tickets: 3)
    assert_response :success
    assert_select "input[name='booking[flight_id]'][value='#{flights(:evening).id}']"
    assert_select "fieldset", 3
    assert_select "input[name='booking[passengers_attributes][2][email]']"
  end

  test "booking saves every passenger, emails each one and shows the booking" do
    assert_difference("Booking.count") do
      assert_difference("Passenger.count", 2) do
        assert_enqueued_emails 2 do
          post bookings_url, params: { booking: {
            flight_id: flights(:evening).id,
            passengers_attributes: {
              "0" => { name: "Grace Hopper", email: "grace@example.com" },
              "1" => { name: "Alan Turing", email: "alan@example.com" }
            }
          } }
        end
      end
    end

    booking = Booking.order(:created_at).last
    assert_redirected_to booking_url(booking)
    follow_redirect!
    assert_select "#passengers li", 2
    assert_select ".flight-summary", /SFO - San Francisco/
  end

  test "missing passenger details show the form again" do
    assert_no_difference("Booking.count") do
      post bookings_url, params: { booking: {
        flight_id: flights(:evening).id,
        passengers_attributes: { "0" => { name: "", email: "" } }
      } }
    end
    assert_response :unprocessable_entity
    assert_select ".alert li", /can't be blank/
  end
end
