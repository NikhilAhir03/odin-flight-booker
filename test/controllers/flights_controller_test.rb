require "test_helper"

class FlightsControllerTest < ActionDispatch::IntegrationTest
  test "the search page has the four dropdowns" do
    get root_url
    assert_response :success
    assert_select "form[method=get] select[name=departure_code] option", 2
    assert_select "select[name=arrival_code] option[value=JFK]"
    assert_select "select[name=date] option", 2
    assert_select "select[name=num_tickets] option", 4
    assert_select "#results", 0
  end

  test "searching shows matching flights below the search form" do
    get flights_url, params: {
      departure_code: "SFO", arrival_code: "JFK", date: 1.day.from_now.to_date.iso8601, num_tickets: 3
    }
    assert_response :success
    assert_select "select[name=departure_code] option[selected][value=SFO]"
    assert_select "#results form[action='/bookings/new'][method=get]"
    assert_select "#results input[type=radio][name=flight_id]", 2
    assert_select "#results input[type=hidden][name=num_tickets][value='3']"
  end

  test "a search with no matches says so" do
    get flights_url, params: { departure_code: "JFK", arrival_code: "SFO", date: 1.day.from_now.to_date.iso8601 }
    assert_select "#results p", /No flights match/
  end
end
