# Odin Flight Booker

A one-way flight booker built for The Odin Project's
[Flight Booker](https://www.theodinproject.com/lessons/ruby-on-rails-flight-booker) project. It also
covers [Sending Confirmation Emails](https://www.theodinproject.com/lessons/ruby-on-rails-sending-confirmation-emails):
every passenger gets their own confirmation email.

## The booking flow

1. **Search** (`/flights`, the home page): four dropdowns for the departure airport, arrival
   airport, date (only dates that have flights) and number of passengers (1-4). The form submits
   with GET back to the same page.
2. **Pick a flight**: matching flights appear under the search form, each with a radio button. That
   form also uses GET and carries the number of passengers in a hidden field to `bookings#new`.
3. **Passenger details**: `bookings#new` builds one blank passenger per ticket and the form uses
   `fields_for` for each one. `Booking` has `accepts_nested_attributes_for :passengers`, so
   `bookings#create` saves the booking and all its passengers at once and then shows the booking.

## Data model

| Model | Columns | Associations |
| --- | --- | --- |
| `Airport` | `code` (unique), `city` | has_many departing_flights / arriving_flights (class Flight) |
| `Flight` | `departure_airport_id`, `arrival_airport_id`, `start_time`, `duration` (minutes) | belongs_to departure_airport / arrival_airport (class Airport), has_many bookings |
| `Booking` | `flight_id` | belongs_to flight, has_many passengers |
| `Passenger` | `name`, `email`, `booking_id` | belongs_to booking |

`Flight.search(departure_code:, arrival_code:, date:)` and `Flight.available_dates` keep the
querying in the model.

## Confirmation emails

`PassengerMailer#confirmation_email` has HTML and plain text versions. After a booking is saved,
one email per passenger is sent with `deliver_later`. In development the
[letter_opener](https://github.com/ryanb/letter_opener) gem opens each email in the browser.

## Run it

```bash
bundle install
bin/rails db:prepare
bin/rails db:seed        # 6 airports and two weeks of flights
bin/rails server
```

Use `bin/rails db:seed:replant` to clear the data and seed again.

## Tests

```bash
bin/rails test
```

The model, request and mailer tests and RuboCop run on GitHub Actions after every push.
