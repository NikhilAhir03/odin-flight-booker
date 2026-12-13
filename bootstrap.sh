#!/usr/bin/env bash
# One-time setup: creates the Rails app around the files already in this
# repository, then commits the result. It removes itself when it is done.
set -euo pipefail
APP_NAME=odin-flight-booker
RAILS_NEW_OPTIONS=""
COMMIT_MESSAGE="Create the flight booker app with airports, flights, bookings and passengers"

APP_NAME="${APP_NAME:?}"
gem install rails --no-document
rails new "/tmp/gen/$APP_NAME" --skip-docker --skip-kamal --skip-thruster --skip-ci $RAILS_NEW_OPTIONS
rsync -a --ignore-existing --exclude .git "/tmp/gen/$APP_NAME/" ./
bundle install

bundle add letter_opener --group development
bin/rails generate migration CreateAirports code:string:uniq city:string
sleep 1
bin/rails generate migration CreateFlights departure_airport:references arrival_airport:references start_time:datetime duration:integer
sleep 1
bin/rails generate migration CreateBookings flight:references
sleep 1
bin/rails generate migration CreatePassengers name:string email:string booking:references
ruby setup/finish.rb
rm -r setup

bin/rails db:migrate
bin/rails db:seed
bin/rubocop -A || true
bin/rails db:test:prepare
bin/rails test

rm -f bootstrap.sh
git config user.name "NikhilAhir03"
git config user.email "nikhilgoziya25@gmail.com"
git add -A
git commit -m "$COMMIT_MESSAGE"
git push
