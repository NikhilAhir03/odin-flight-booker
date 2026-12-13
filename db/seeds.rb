# Airports and two weeks of flights for the flight booker.
# Run with: bin/rails db:seed (or db:seed:replant to start again from scratch).

airports = {
  "SFO" => "San Francisco",
  "JFK" => "New York",
  "LAX" => "Los Angeles",
  "ORD" => "Chicago",
  "SEA" => "Seattle",
  "BOS" => "Boston"
}.map do |code, city|
  Airport.find_or_create_by!(code: code) { |airport| airport.city = city }
end

# Rough flight times in minutes, keyed by the two airport codes in alphabetical order.
durations = {
  %w[LAX SFO] => 85, %w[SEA SFO] => 120, %w[LAX SEA] => 165,
  %w[BOS JFK] => 75, %w[JFK ORD] => 150, %w[BOS ORD] => 155
}

start_day = Date.current
airports.permutation(2).each_with_index do |(from, to), index|
  duration = durations.fetch([ from.code, to.code ].sort, 300)

  (0...14).each do |offset|
    [ 7, 13, 19 ].each do |hour|
      start_time = (start_day + offset).in_time_zone.change(hour: hour, min: (index * 5) % 60)
      Flight.find_or_create_by!(departure_airport: from, arrival_airport: to, start_time: start_time) do |flight|
        flight.duration = duration
      end
    end
  end
end

puts "Seeded #{Airport.count} airports and #{Flight.count} flights."
